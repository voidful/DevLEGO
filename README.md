# DevLEGO

> A modular, Docker-based development environment you assemble like LEGO bricks. Pick the bricks you want, snap them together, and reach your stack from the browser, a web terminal, or a local shell.

[![Docker Image](https://img.shields.io/badge/docker-voidful%2Fdevlego--1-2496ED?logo=docker&logoColor=white)](https://hub.docker.com/r/voidful/devlego-1)
[![License: MIT](https://img.shields.io/badge/license-MIT-2ecc71)](./LICENSE)
[![Version](https://img.shields.io/badge/version-0.2.0-3498db)](https://github.com/voidful/DevLEGO)
[![GitHub Pages](https://img.shields.io/badge/demo-GitHub%20Pages-f1c40f?logo=github&logoColor=white)](https://voidful.github.io/DevLEGO/)

**[Landing page & demo](https://voidful.github.io/DevLEGO/)** · **[Builder](https://voidful.github.io/DevLEGO/builder.html)** · **[GitHub](https://github.com/voidful/DevLEGO)**

---

[Documentation](docs) · [Python package](pyproject.toml) · [Tests](tests) · [Compose configuration](docker-compose.yml)

## What is the smallest local setup?

**Shell only.** With all four service flags off, the entrypoint starts no
network service and publishes **zero host ports**. Claude Code, Codex and
the development tools remain installed. Use `docker compose exec main bash`
with a running Compose container, or `docker exec -it devlego bash` with the
standalone Builder container. The image installs OpenSSH, but the entrypoint
does not start `sshd`. Port 38000 is only a configuration value.

Check your plan from the repository root without Docker, credentials or
network access. These commands only print a plan. They use exported flags
and ignore `.env`. The minimal preview applies to this command alone.

```sh
bash services.sh --minimal
bash services.sh
ENABLE_CODE_SERVER=false ENABLE_TTYD=false bash services.sh
```

| Profile | Services and container TCP ports | Published on the host |
| --- | --- | --- |
| Shell only | None | None |
| Base Compose, defaults | Code Server 38001, Lab 38002, Notebook 38003, ttyd 38004 | None |
| Builder, only Lab selected, host 49002 | Lab 38002 | `127.0.0.1:49002` → 38002 |

[Open the Builder](https://voidful.github.io/DevLEGO/builder.html) or open
`docs/builder.html` locally to select a profile and change host ports.
The Builder shows the intended mappings. It cannot check currently occupied
ports, service readiness or the configuration of an existing container.

## What is DevLEGO

DevLEGO is a single Docker image that you build from a set of interchangeable **bricks** (components). Choose the IDEs, notebooks, terminals, and tooling you want, and DevLEGO bakes them into one container you can reach three ways:

- In your **browser** — VS Code (Code Server), JupyterLab, Jupyter Notebook
- In a **web terminal** — a full shell in a browser tab (ttyd)
- From your **terminal** — use Docker exec to open the container shell

It's **GPU-ready** out of the box: the image is built on the NVIDIA base image [`nvcr.io/nvidia/mxnet:24.06-py3`](https://catalog.ngc.nvidia.com/orgs/nvidia/containers/mxnet), and `docker-compose.yml` reserves your GPU for the container, so CUDA-capable workloads just work.

Like LEGO, the value is in the modularity: every brick is one small shell script in `component/`, and turning the browser-facing services on or off is a single environment variable. **New in 0.2.0:** the [Claude Code](https://www.npmjs.com/package/@anthropic-ai/claude-code) and [Codex](https://www.npmjs.com/package/@openai/codex) agentic coding CLIs come pre-installed in every terminal.

## Components

Every brick that ships with DevLEGO:

| Brick | What it is | Port | Toggle |
| --- | --- | --- | --- |
| **Code Server** | VS Code in the browser — a full IDE in a tab | `38001` | `ENABLE_CODE_SERVER=false` |
| **JupyterLab** | Notebooks + IDE | `38002` | `ENABLE_JUPYTER_LAB=false` |
| **Jupyter Notebook** | Classic notebooks | `38003` | `ENABLE_JUPYTER_NOTEBOOK=false` |
| **ttyd** | A full terminal in a browser tab | `38004` | `ENABLE_TTYD=false` |
| **OpenSSH** | Installed, daemon stopped | None | No startup toggle |
| **Conda (Miniconda)** | Environment manager | — | Always installed |
| **uv** | Fast Python package/env manager | — | Always installed |
| 🧱 **Claude Code** `@anthropic-ai/claude-code` | Anthropic agentic coding CLI | CLI | **New in 0.2.0 · pre-installed** |
| 🧱 **Codex** `@openai/codex` | OpenAI coding CLI | CLI | **New in 0.2.0 · pre-installed** |

Also baked into every image: `git`, `git-lfs`, `vim`, `nano`, `htop`, `ncdu`, `cmake`, `build-essential`, `g++`, `ffmpeg`, `wget`, `curl`, `screen`.

The four service bricks (Code Server, JupyterLab, Jupyter Notebook, ttyd) default to **ON**. The AI CLIs have no port and no toggle — they're always installed and ready in any terminal.

## Quickstart

Clone the source and preview the services before building anything.

```sh
git clone https://github.com/voidful/DevLEGO.git
cd DevLEGO
bash services.sh --minimal
docker compose config --quiet
```

For a standalone local container, review the image credentials in
`docker-compose.yml` and replace the placeholder before building. Credentials
are baked into this image. Keep it private and never put API keys in build
arguments. Run `docker compose -p devlego build main` and then copy the
command from the [Builder](https://voidful.github.io/DevLEGO/builder.html).
With Code Server enabled at the default host port, visit
`http://127.0.0.1:38001` after startup.

### Existing GPU Compose deployment

The base Compose file expects a compatible GPU host and an external
`devlego` network. It uses privileged mode, host IPC and mounts `/home` and
`./data`. Review these settings first. The default network can reach enabled
services, but the Compose file has no host port mappings. An optional
reverse proxy is a separate configuration.

1. In a new checkout create `.env` from `.env.example` if needed. For a
   shell-only container use the four flags [below](#enable--disable-components).
2. Check `docker compose config --quiet`. Create the network with
   `docker network create devlego` if missing.
3. Start with `docker compose up -d --build`. Inspect `docker compose ps`
   and enter with `docker compose exec main bash`.

## Configuring the AI CLIs

API keys are optional — unset keys are simply omitted, so the container still builds and runs without them. To authenticate Claude Code or Codex, provide keys via a `.env` file next to `docker-compose.yml` (Compose auto-loads it) or via your host shell. Start by copying the template:

```bash
cp -n .env.example .env
```

Then fill in the keys you need. The following variables are passed through to the container:

| Variable | CLI | Notes |
| --- | --- | --- |
| `ANTHROPIC_API_KEY` | Claude Code | API key |
| `ANTHROPIC_AUTH_TOKEN` | Claude Code | Optional — bearer-token gateways/proxies |
| `ANTHROPIC_BASE_URL` | Claude Code | Optional — custom/proxied API endpoint |
| `OPENAI_API_KEY` | Codex | API key |
| `CODEX_API_KEY` | Codex | Optional — key for non-interactive `codex exec` (CI) |

Compose uses the bare `- VAR` passthrough form, so any variable you leave unset is omitted from the container entirely (not set to an empty string). See [`.env.example`](./.env.example) for the full template.

> Codex's base URL is configured via its `config.toml` (`openai_base_url`), not an environment variable, so there is no `OPENAI_BASE_URL` passthrough.

## Enable / disable components

The four browser-facing service bricks are on by default. Disable any of them by setting its `ENABLE_*` variable to `false` (in `.env` or your host shell, picked up by `docker-compose.yml`):

```bash
ENABLE_CODE_SERVER=false
ENABLE_JUPYTER_LAB=false
ENABLE_JUPYTER_NOTEBOOK=false
ENABLE_TTYD=false
```

Use lowercase `true` and `false`. A nonempty invalid value stops startup. Recreate the container after editing `.env`. Shell variables take precedence over `.env`.

## The Builder

The [Builder](https://voidful.github.io/DevLEGO/builder.html) generates a
standalone `docker run` command for `devlego-main`. Disabled services get no
mapping. Each enabled port binds to IPv4 loopback. Forwarding AI CLI keys is
opt-in. It uses the named volume `devlego-data`, separate from the base
Compose bind mount `./data`. It does not request privileged mode, the GPU
reservation, host IPC or `/home` access. Review the command before use.

## Configuration files

| File | What it controls |
| --- | --- |
| `docker-compose.yml` | Username/password, mounted volumes, GPU reservation, and API-key env passthrough |
| `ports.sh` | Container port numbers used at build and startup |
| `services.sh` | Read-only preview and shared startup switches |
| `versions.sh` | Pinned tool and VS Code extension versions |
| `component/*.sh` | One shell script per brick — the heart of each component |

## Add your own brick

Adding a component is deliberately LEGO-simple:

1. Drop a shell script into `component/` (for example `component/my-brick.sh`) that installs and sets up your tool.
2. Wire two lines into the `Dockerfile` — one `COPY` and one `RUN`:

   ```dockerfile
   COPY component/my-brick.sh .
   RUN bash ./my-brick.sh
   ```

3. Rebuild with `docker compose up -d --build`.

That's the whole contract. If your brick exposes a port, add it to `ports.sh`; if it pins a version, add it to `versions.sh`.

## Check the configuration offline

Run `python3 -m unittest discover -s tests -v` with Python 3.10+ and Bash.
This checks all 16 service combinations, disabled ports, the defaults and
invalid flags without invoking Docker or starting services. If you customize
container ports in `ports.sh`, rebuild the image and update the Builder's
container targets in `docs/builder.html`. Host-only port changes are made
directly in the Builder.

## Credits & references

DevLEGO is inspired by these excellent projects:

- [pojntfx/pojde](https://github.com/pojntfx/pojde) — browser-based development environments over SSH
- [p208p2002/docker-for-ai-dev](https://github.com/p208p2002/docker-for-ai-dev) — Docker setups for AI development

Built by [voidful (Eric Lam)](https://github.com/voidful).

## License

Released under the [MIT License](./LICENSE) — Copyright (c) 2024 Eric Lam.
