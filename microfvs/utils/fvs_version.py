import fvs_runtime

from microfvs.enums import FvsVariant


def get_fvs_versions() -> dict[str, str]:
    """Gets the FVS version of each variant, e.g. `"2027.1.1"`."""
    versions = {}
    for v in FvsVariant:
        source = fvs_runtime.provenance(v)["source"]
        versions[f"{v.description} ({v.value})"] = source["ref"]
    return versions
