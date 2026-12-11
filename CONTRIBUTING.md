# Contributing to MicroFVS

## Development

A **dev container** is provided under [`.devcontainer/`](.devcontainer/) for VS Code and Cursor. Open the repository with **Dev Containers: Reopen in Container** to get the `dev` Docker target, Python tooling, and extensions preconfigured. On first open, `postCreateCommand` runs `uv sync --frozen --extra dev` (creating a project-local `.venv` in your clone, gitignored) and installs pre-commit hooks. After pulling changes that touch the Dockerfile or lockfile, **rebuild** the dev container (or run `uv sync --extra dev` manually).

The `.venv` directory lives on your host via the bind-mounted workspace (Linux binaries from the container). You can delete it and re-run `uv sync --extra dev` to recreate.

To run the API locally inside the dev container:

```bash
uv run uvicorn microfvs.main:app --host 0.0.0.0 --port 8080 --reload
```

Then open `http://localhost:8080/docs` on your machine. The dev container serves at the site root for convenience; the production Docker image uses `--root-path /microfvs` intended for use behind a reverse proxy.

If you don't want to use a dev container, install dev dependencies and hooks the same way before opening a pull request:

```bash
uv sync --extra dev
uv pre-commit install
```

Hooks run on each commit (secret scan, Ruff, mypy). Run them manually with `pre-commit run --all-files`. CI runs the same checks on on files included in pull requests via the Lint workflow.

## Releases

Versioning is automated with [Release Please](https://github.com/googleapis/release-please). You don't tag or bump versions by hand:

1. Merge PRs to `main` as usual. Because this repo squash-merges, the **PR title becomes the commit subject** and must follow [Conventional Commits](https://www.conventionalcommits.org/) (enforced by the `Validate PR Title` check).
2. Release Please keeps an open **"Release PR"** that accumulates the changelog and the next semver version.
3. Merging that Release PR creates the GitHub release + git tag and triggers the package and image publishing.

### Which PRs cut a release

Every PR opens or updates the Release PR except `ci:`, `chore:` and `test:`, the changelog sections hidden in `release-please-config.json`. Until 1.0, a breaking change (`feat!:`) bumps the minor version and everything else bumps the patch. To cut a release without waiting for one, merge a PR with a `Release-As: x.y.z` footer in its description.

### Python and R release separately

The Python package (repo root) and the R package (`r/`) each get their own Release PR, version and changelog. Python tags stay `vX.Y.Z`; R tags are `microfvs-r-vX.Y.Z`, with notes in `r/NEWS.md`, and R releases are not marked "Latest" on GitHub.

Release Please assigns each merged PR by the files it changes: a PR that changes only files under `r/` counts for R alone, and any other PR counts for Python, including one that also changes `r/`. Keep R changes in PRs that touch only `r/`, so they don't appear in the Python changelog or bump its version.

### Publishing

When a release is cut, the deployable `microfvs` Docker stage (linux/amd64) is built and, after the test suite and a runtime health check pass, pushed to two registries:

- **Public (open science):** `ghcr.io/vibrant-planet-open-science/microfvs`, described in [docs/hosting.md](docs/hosting.md#published-images).
- **Private (Vibrant Planet deployment):** an Amazon ECR repository (`vibrant-planet/microfvs`, `us-west-2`) used by Vibrant Planet's hosted service.

The same release builds the sdist and wheel, checks the wheel's contents, and runs one simulation from it. It publishes them to [PyPI](https://pypi.org/p/microfvs) once a reviewer approves the `pypi` environment. Approve the `pypi` and `prod` deployments together: later pushes to `main` wait until both finish.

## Deployment

This repository only builds and publishes images; deployment is handled separately in Vibrant Planet's infrastructure repository.
