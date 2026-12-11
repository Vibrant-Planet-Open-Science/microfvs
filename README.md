# MicroFVS

MicroFVS lets you run the [Forest Vegetation Simulator (FVS)](https://www.fs.usda.gov/managing-land/forest-management/fvs) from Python, either on your own computer or through a web service. It was developed by [Vibrant Planet](https://www.vibrantplanet.net/).

[FVS](https://www.fs.usda.gov/managing-land/forest-management/fvs) is a forest growth-and-yield model developed by the USDA Forest Service . Given measurements of the trees in a forest stand, it projects how the stand will grow and change over the coming decades, and how management (such as thinning) or disturbances (such as fire) would change that.

MicroFVS was designed to streamline the parts of using FVS that usually take the most setup time and effort:

- **Installing FVS.** One `pip install` gets you FVS on Windows, macOS or Linux.
- **Preparing inputs.** You describe stand and tree initialization data for FVS in Python or as a table. MicroFVS checks them for common data-entry mistakes and converts them to the format FVS reads.
- **Simulation instructions.** FVS follows instructions defined in a plain text file called a keyfile. MicroFVS builds keyfiles for you from templates and from a library of ready-made treatments and disturbances. The library includes a [national compendium of silvicultural treatments](https://doi.org/10.2737/RDS-2022-0037)[^1], written by silviculture experts from each US Forest Service region and research station.
- **Reading results.** FVS's output tables come back as [pandas](https://pandas.pydata.org/) DataFrames, along with any warnings or errors FVS reported.

[^1]: Houtman, Rachel M.; Day, Michelle A.; Hooten, Erin; Ritchie, Martin W.; Jain, Theresa B.; Schuler, Thomas M. 2023. Forest Vegetation Simulator keyword component (KCP) files associated with the compendium of silvicultural treatments for forest types in the United States. Updated 04 June 2024. Fort Collins, CO: Forest Service Research Data Archive. https://doi.org/10.2737/RDS-2022-0037

MicroFVS is designed to support FVS simulations that run from start to finish once you provide the input data and instructions. If you want lower-level control over FVS behavior including the ability to interact with FVS during simulations, check out [fvs2py](https://github.com/Vibrant-Planet-Open-Science/fvs2py) or [rFVS](https://github.com/USDAForestService/ForestVegetationSimulator-Interface/tree/main/rFVS).

## Getting started with MicroFVS

| If you want to… | Install |
| --- | --- |
| Run FVS on your own computer from Python, for example in a Jupyter notebook | `microfvs[local]` |
| Use a MicroFVS web service that someone else provides | `microfvs[client]` |
| Run your own MicroFVS web service | `microfvs[server]`, or the [Docker image](https://github.com/Vibrant-Planet-Open-Science/microfvs/blob/main/docs/hosting.md#published-images) |

MicroFVS needs Python 3.12 or newer. Install it with `pip`, choosing the `local`, `client` or `server` flavor you want in brackets:

```bash
pip install "microfvs[local]"
```

The `local` option installs FVS shared libraries onto your machine through [fvs2py](https://github.com/Vibrant-Planet-Open-Science/fvs2py) and [fvs-runtime](https://github.com/Vibrant-Planet-Open-Science/fvs-runtime). It currently supports Windows (64-bit Intel or AMD), macOS 15 or newer on Apple Silicon, and Linux (64-bit Intel, AMD or ARM). This installation is separate from any other installation of FVS, such as the Forest Service's Windows desktop installer, and won't conflict with it.

The `client` install works anywhere Python does. It is a lighter-weight installation that enables you to run FVS through the web service, but does not include the libraries needed to run FVS on your own machine.

## Run your first simulation

With `microfvs[local]` installed, this simulates 50 years of growth on a small Pacific Northwest stand, with a commercial thinning. It reads the stand and its trees from two sample files in this repository, [`stands.csv`](https://github.com/Vibrant-Planet-Open-Science/microfvs/blob/main/examples/data/stands.csv) and [`trees.csv`](https://github.com/Vibrant-Planet-Open-Science/microfvs/blob/main/examples/data/trees.csv). Download them, or point the paths at your own files.

```python
import pandas as pd

from microfvs import local
from microfvs.enums import FvsOutputTableName
from microfvs.models import FvsStandInit, FvsTreeInit

# load your tree and stand data from whatever format you keep it in
stands = pd.read_csv("stands.csv")
trees = pd.read_csv("trees.csv")

# choose one stand to simulate, and the trees measured in it.
stand_init = FvsStandInit.from_dataframe(stands, stand_id=12345)
tree_init = FvsTreeInit.from_dataframe(trees, stand_id=12345)

result = local.run(
    stand_init,
    tree_init,
    template_params={"num_cycles": 10, "cycle_length": 5},  # 10 cycles of 5 years
    treatments=["06-03"],  # a commercial thinning from USFS Region 6
)

result.fvs_data[FvsOutputTableName.FVS_SUMMARY2]  # stand summary, one row per cycle
```

The example above creates `stand_init` and `tree_init` from your raw data, checking for all columns that FVS requires and employing several data quality checks. Any table pandas can read works too, such as an Excel sheet or a database query.

`result.fvs_data` holds every output table FVS produced. `result.fvs_warnings` and `result.fvs_errors` list any problems FVS reported, and `result.outfile` is FVS's full plain-text output report.

For a step-by-step walkthrough, including checking your data and choosing treatments and disturbances, see the [Getting Started notebook](https://github.com/Vibrant-Planet-Open-Science/microfvs/blob/main/examples/Getting%20Started%20with%20MicroFVS.ipynb).

## Using a MicroFVS web service

`MicroFvsClient` sends simulation requests to a web service. This is intended to support users who don't want to take on the responsibility to keep FVS up-to-date on their own machine, use an operating system that FVS can't currently be installed on, or who want to outsource the computation of FVS simulations to a server instead of their own machine.

`MicroFvsClient.run` takes the same inputs and produces the same outputs as `local.run`. Switching between running simulations on your computer and running on a web service is a one-line change:

```python
from microfvs.client import MicroFvsClient

client = MicroFvsClient()
result = client.run(stand_init, tree_init, treatments=["06-03"])
```

To connect to a hosted MicroFVS web service, you will need to set the following environment variables before creating the `client` in the example above. Get the values from whoever is hosting the web service. These work like a username and password, so keep them private. This repository ignores `.env` files, if you decide to keep them in one.

| Variable | What it is |
| --- | --- |
| `MICROFVS_BASE_URL` | The service's web address |
| `MICROFVS_TOKEN_URL` | The address where the client signs in |
| `MICROFVS_CLIENT_ID` | Your client ID, like a username |
| `MICROFVS_CLIENT_SECRET` | Your client secret, like a password |
| `MICROFVS_API_KEY` | A key sent with every request, which the service uses to identify you and apply usage limits |

To connect to a service running on your own computer instead (see [below](#running-your-own-microfvs-web-service)), pass its address and turn sign-in off:

```python
client = MicroFvsClient("http://localhost:8080", auth=False)
client.healthcheck()
```

Without `auth=False`, a client that finds the variables above refuses to send them to a plain `http://` address. Leave `/microfvs` off the address: the service answers at the root even when it is set up to run under that path.

## Running your own MicroFVS web service

To start the service on your own computer from the published Docker image:

```bash
docker pull ghcr.io/vibrant-planet-open-science/microfvs:latest
docker run -p 8080:8080 ghcr.io/vibrant-planet-open-science/microfvs:latest
```

For building the image yourself, running without Docker, version tags, and setting the service up behind a web server, see [Running your own MicroFVS web service](https://github.com/Vibrant-Planet-Open-Science/microfvs/blob/main/docs/hosting.md).

## Contributing

To work on MicroFVS itself, see [CONTRIBUTING.md](https://github.com/Vibrant-Planet-Open-Science/microfvs/blob/main/CONTRIBUTING.md).
