# Named stage so Dependabot can track the uv version.
FROM ghcr.io/astral-sh/uv:0.13 AS uv

FROM python:3.12-slim-trixie AS python-base
# Pull in Debian security fixes published since the base image was built.
RUN apt-get update \
    && apt-get upgrade -y --no-install-recommends \
    && rm -rf /var/lib/apt/lists/*
COPY --from=uv /uv /uvx /bin/

FROM python-base AS microfvs
LABEL org.opencontainers.image.licenses=MIT
ENV UV_PROJECT_ENVIRONMENT=/opt/venv \
    PATH="/opt/venv/bin:$PATH"
WORKDIR /code
COPY pyproject.toml uv.lock /code/
RUN uv sync --frozen --no-dev --extra server --no-install-project
COPY microfvs /code/microfvs
EXPOSE 8080
# Keep-alive above the ALB's 60 s idle timeout; uvicorn's 5 s default causes stray 502s.
CMD ["uvicorn", "microfvs.main:app", "--host", "0.0.0.0", "--port", "8080", "--root-path", "/microfvs", "--timeout-keep-alive", "65"]

FROM python-base AS dev
WORKDIR /workspaces/microfvs
