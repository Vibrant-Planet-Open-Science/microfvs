# Running your own MicroFVS web service

This guide is for people who want to host MicroFVS themselves. To run simulations, see the [README](../README.md).

## Start the service

### With Python

If you already use Python, this is the quickest way to try the service on your own computer. Install MicroFVS with the `server` extra and start it:

```bash
pip install "microfvs[server] @ git+https://github.com/Vibrant-Planet-Open-Science/microfvs"
uvicorn microfvs.main:app --port 8080
```

The service is then at `http://localhost:8080`, and only your computer can reach it. This works on Windows (64-bit Intel or AMD), macOS 15 or newer on Apple Silicon, and Linux (64-bit Intel, AMD or ARM). On other computers, use Docker.

### With Docker

To run the service on a server, use [Docker](https://www.docker.com/), which packages MicroFVS with everything it needs, so the server doesn't need Python.

#### Published images

Each release from this repo publishes a `microfvs` Docker image (linux/amd64) to `ghcr.io/vibrant-planet-open-science/microfvs`.

Download the most recent release and start the service. The service listens on port 8080 inside the container; `-p 8080:8080` makes it reachable on port 8080 of your computer.

```bash
docker pull ghcr.io/vibrant-planet-open-science/microfvs:latest
docker run -p 8080:8080 ghcr.io/vibrant-planet-open-science/microfvs:latest
```

Every release gets two tags that never change: its version number, such as `v0.3.4`, and `sha-` followed by the short ID of the commit it was built from. The `latest` tag moves to each new release as it's published. Use `latest` to try MicroFVS out, and a version number for anything you want to keep running the same way. The [releases page](https://github.com/Vibrant-Planet-Open-Science/microfvs/releases) lists every version.

#### Build the image yourself

To build the image from this repository instead, you'll need [Git](https://git-scm.com/) and Docker installed:

```bash
git clone https://github.com/Vibrant-Planet-Open-Science/microfvs.git
cd microfvs
docker build --target microfvs -t microfvs .
```

Then start it with the name you gave it:

```bash
docker run -p 8080:8080 microfvs
```

#### Serve from the root

The Docker image is set up to run the service under the path `/microfvs` (for example `https://example.org/microfvs/`), which is typical when it shares a web address with other services. Uvicorn, the program that serves MicroFVS, is started with `--root-path /microfvs` in the image. It doesn't work this out from the `X-Forwarded-Prefix` header.

To serve it from the root of the address instead, for example for a quick test on your own computer, override the start command:

```bash
docker run -p 8080:8080 ghcr.io/vibrant-planet-open-science/microfvs:latest \
    uvicorn microfvs.main:app --host 0.0.0.0 --port 8080
```

If you built the image yourself, use `microfvs` in place of the published image's name.

## Explore the documentation

The service comes with interactive documentation in your web browser, where you can see and try every request it accepts.

- Under the default `/microfvs` path, open it through a reverse proxy (below) at `http://localhost:<your-port>/microfvs/docs`, or wherever the service is hosted, such as `https://example.org/microfvs/docs`.
- If you started it at the root instead, open `http://localhost:<your-port>/docs`.

Requests to the service follow the same pattern, for example `https://example.org/microfvs/run`, or `http://localhost:<your-port>/run` when running at the root.

## Reverse proxy

A reverse proxy is a web server, such as nginx, that sits in front of the service and forwards requests to it. It's recommended both on your own computer and in production.

When the proxy strips the `/microfvs` prefix before forwarding requests (the usual nginx setup), Uvicorn's `--root-path` must match that prefix. That keeps the documentation pages and the home page's link to `/docs` working under the prefix.

Example nginx configuration, which strips the prefix before the service sees the request:

```nginx
location /microfvs/ {
    proxy_pass http://127.0.0.1:8080/;
    proxy_set_header Host $host;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
}
```

With this setup, people reach `https://example.org/microfvs/docs`, and nginx forwards `/docs` to the container. Don't open the container directly at `/docs` while `--root-path` is set: the documentation page expects the prefixed address.
