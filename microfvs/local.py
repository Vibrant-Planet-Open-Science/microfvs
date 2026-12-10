import os
import sqlite3
import subprocess
import sys
import tempfile
import warnings

import pandas as pd

try:
    import fvs_runtime  # noqa: F401  (only checks that FVS is installed)
except ImportError:
    msg = "fvs-runtime is missing, fix with: pip install 'microfvs[local]'"
    raise ImportError(msg) from None

from microfvs.constants import FVS_DATABASE_NAME, STAND_ID_COLUMN_NAME
from microfvs.enums import FvsKeyfileTemplate
from microfvs.models import (
    FvsEvent,
    FvsKeyfile,
    FvsResult,
    FvsStandInit,
    FvsStandStockParams,
    FvsTreeInit,
    FvsTreeInitRecord,
)


def run(
    stand_init: FvsStandInit,
    tree_init: FvsTreeInit | None = None,
    *,
    template: str = FvsKeyfileTemplate.DEFAULT,
    template_params: dict | None = None,
    treatments: list[str | FvsEvent] | None = None,
    disturbances: list[str | FvsEvent] | None = None,
    stand_stock_params: FvsStandStockParams = FvsStandStockParams(),
) -> FvsResult:
    """Runs FVS on a single stand on this machine.

    Takes the same arguments as `MicroFvsClient.run`, which runs on the
    service instead.

    Args:
        stand_init (FvsStandInit): Stand initialization data.
        tree_init (FvsTreeInit, optional): Tree initialization data for
            one or more stands. If not provided, bare ground will be
            simulated.
        template (str, optional): FVS keyfile template to use. Defaults
            to FvsKeyfileTemplate.DEFAULT
        template_params (dict, optional): Template variables
            (e.g. num_cycles, cycle_length, custom placeholders).
            `variant` and `stand_id` are always derived from
            `stand_init`.
        treatments (list[str | FvsEvent], optional): Treatment events
            to inject into the keyfile. Accepts FvsEvent objects or
            string keys resolved via the event library.
        disturbances (list[str | FvsEvent], optional): Disturbance
            events to inject into the keyfile. Same coercion rules
            as treatments.
        stand_stock_params (FvsStandStockParams): Optional set of
            parameters to govern the generation of a Stand and Stock
            Table in the FVS outputs. Default is to produce the Stand
            and Stock Table, and to do so using DBH classes of 4 inches
            and a large diameter category starting at 48 inches DBH.

    Returns:
        A single FvsResult.
    """
    keyfile = FvsKeyfile(
        variant=stand_init.variant,
        stand_id=stand_init.stand_id,
        template=template,
        template_params=template_params or {},
        treatments=treatments,
        disturbances=disturbances,
    )
    return run_keyfile(stand_init, tree_init, keyfile, stand_stock_params)


def run_keyfile(
    stand_init: FvsStandInit,
    tree_init: FvsTreeInit | None,
    keyfile: FvsKeyfile,
    stand_stock_params: FvsStandStockParams = FvsStandStockParams(),
) -> FvsResult:
    """Runs FVS on a single stand using an already-built keyfile.

    Prefer `run`, which builds the keyfile and takes the same arguments
    as `MicroFvsClient.run`. Use this only when you already have a
    validated `FvsKeyfile`, as the web service does.

    Args:
        stand_init (FvsStandInit): Stand initialization data.
        tree_init (FvsTreeInit, optional): Tree initialization data. If
            not provided, bare ground will be simulated.
        keyfile (FvsKeyfile): Keyfile built for `stand_init`.
        stand_stock_params (FvsStandStockParams): Controls
            Stand-and-Stock table generation in FVS outputs.

    Returns:
        A single FvsResult.
    """
    if tree_init is None:
        tree_init_df = pd.DataFrame(
            columns=list(FvsTreeInitRecord.model_fields.keys())
        )
    else:
        tree_init_df = tree_init.to_dataframe()
        tree_stand_ids = set(tree_init_df[STAND_ID_COLUMN_NAME].unique())
        if stand_init.stand_id not in tree_stand_ids:
            warnings.warn(
                f"stand_id '{stand_init.stand_id}' not found in tree_init "
                f"(found: {tree_stand_ids}). Will simulate bare ground.",
                stacklevel=2,
            )

    with tempfile.TemporaryDirectory() as temp_dir:
        db_path = os.path.join(temp_dir, FVS_DATABASE_NAME)
        conn = sqlite3.connect(db_path)
        try:
            stand_data = stand_init.to_dataframe()
            stand_id = stand_init.stand_id

            stand_data.to_sql(
                "fvs_standinit", conn, if_exists="replace", index=False
            )
            tree_data = tree_init_df.loc[
                tree_init_df[STAND_ID_COLUMN_NAME] == stand_id
            ]
            tree_data.to_sql(
                "fvs_treeinit", conn, if_exists="replace", index=False
            )
        finally:
            conn.close()

        keyfile_path = os.path.join(temp_dir, keyfile.name + ".key")
        with open(keyfile_path, "w") as f:
            f.write(keyfile.content)

        fvs_args = [
            f"--variant={keyfile.fvs_variant.lower()}",
            f"--keywordfile={keyfile.name}.key",
        ]
        process = subprocess.run(
            [sys.executable, "-m", "fvs2py.cli", *fvs_args],
            capture_output=True,
            cwd=temp_dir,
        )
        # FvsResult.command is returned to API callers; leave out the
        # interpreter's local path.
        process.args = ["fvs", *fvs_args]

        return FvsResult.from_files(
            fvs_keyfile=keyfile,
            process=process,
            path_to_dbout=db_path,
            path_to_outfile=keyfile_path.replace(".key", ".out"),
            add_stand_stock=stand_stock_params.add_stand_stock,
            dbh_class=stand_stock_params.dbh_class,
            large_dbh=stand_stock_params.large_dbh,
        )
