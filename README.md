# Qwen4-35B-A3B on Strata (RTX 3090)

Docker setup for serving **Qwen4-35B-A3B (UD-IQ4_XS)** locally with
[Strata](https://github.com/Niko1221/Strata) on an NVIDIA RTX 3090.

The container exposes an OpenAI-compatible API (and an Anthropic-compatible
endpoint), uses MTP drafting, int8 KV cache and a 262k-token context by
default, and keeps all models and runtime state in a local `./strata-data`
volume that is never committed to Git.

## What's inside

| File | Purpose |
| --- | --- |
| `Dockerfile` | Builds the image: Strata 0.2.26 control, q4_lite engine 0.1.74, generic engine 0.1.73, MTP enabled. |
| `compose.yaml` | Runs the container with the 3090 preset, GPU reservation, healthcheck and the `./strata-data` volume. |
| `.env.example` | Template for local settings. Copy it to `.env` (ignored by Git). |
| `.dockerignore` | Keeps the model folder and the rest of the repo out of the Docker build context. |
| `strata-data/` | Downloaded models, packs, API key and caches (Git-ignored, tens of GB). |

## Requirements

- NVIDIA RTX 3090 (24 GB) or comparable Ampere+ GPU
- NVIDIA driver **575+** for `cuda12`, **580+** for `cuda13`
- [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html)
- Docker Engine with Compose v2
- **64 GB host RAM minimum, 128 GB recommended** — the 3090 preset keeps a
  large PLE table and expert arena in host memory
- **~60 GB free disk** for model downloads and caches
- An AVX2-capable CPU

## Quick start

```sh
git clone https://github.com/bgeneto/qwen4-35b-a3b-strata-3090.git
cd qwen4-35b-a3b-strata-3090

cp .env.example .env
# Edit .env: set STRATA_GPU_ID, port/bind address and a strong API key.
# Generate one with: openssl rand -hex 24

docker compose build
docker compose up -d
docker compose logs -f strata
```

The first start downloads the model files (tens of GB) into `./strata-data`.
The healthcheck has a 2-hour start period: the container shows `starting`
while it downloads/loads and `healthy` once the API answers. Check with:

```sh
docker compose ps
curl http://127.0.0.1:8080/health
```

Model data is not part of the repository. If `./strata-data` is already
populated, it is reused; otherwise it is downloaded on first start.

If you leave `STRATA_API_KEY` empty, Strata generates a key on first start.
Read it with:

```sh
docker compose exec strata strata launch --show-key --preset qwen4-3090
```

## Configuration

All variables live in `.env` (see `.env.example`):

| Variable | Default | Description |
| --- | --- | --- |
| `STRATA_GPU_ID` | `0` | NVIDIA GPU index used by the container (see `nvidia-smi`). |
| `STRATA_BIND` | `127.0.0.1` | Host bind address. Use `0.0.0.0` only with a strong API key and a firewall. |
| `STRATA_PORT` | `8080` | Host port for the API. |
| `STRATA_CONTEXT` | `262144` | Context window in tokens. |
| `STRATA_PARALLEL` | `1` | Simultaneous request slots (1–8). |
| `STRATA_VISION` | `off` | Vision mode: `off`, `on`, `gpu` or `cpu`. |
| `STRATA_API_KEY` | *(empty)* | Bearer token clients must send. Empty = generated and persisted in the volume. |
| `STRATA_CUDA_VARIANT` | `cuda12` | Strata engine build: `cuda12` or `cuda13`. |

The 3090-specific engine settings (`DRAFTING=mtp`, `KV=int8`, `TUNE=skip`,
`PRESET=qwen4-3090`, PLE/conversation-cache tuning) are defined in
`compose.yaml`. Adjust them there for other GPUs or workloads.

## API

OpenAI-compatible base URL: `http://127.0.0.1:8080/v1`

```sh
# List models (the model name to use in requests is returned here)
curl -s http://127.0.0.1:8080/v1/models \
  -H "Authorization: Bearer $STRATA_API_KEY"

# Chat completion
curl -s http://127.0.0.1:8080/v1/chat/completions \
  -H "Authorization: Bearer $STRATA_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "qwen4-35b-a3b-ud-iq4_xs",
    "messages": [{"role": "user", "content": "Hello!"}]
  }'
```

`GET /health` answers without a key; every other request needs
`Authorization: Bearer <key>`.

For Anthropic-compatible clients (for example Claude Code), use
`http://127.0.0.1:8080` as the base URL and the same key.

## Operations

```sh
docker compose logs -f strata     # follow startup, downloads and requests
docker compose ps                 # health status
docker compose down               # stop and remove the container
docker compose build --no-cache   # rebuild after changing the Dockerfile
```

To update Strata, bump the versions in `Dockerfile` and rebuild. Model files
and settings remain in `./strata-data`.

## Security notes

- `.env` is **Git-ignored** and only `.env.example` is committed.
- `./strata-data/` is **Git-ignored**: it contains the models, the generated
  API key (`strata-data/state/api-key`) and conversation data.
- Keep `STRATA_BIND=127.0.0.1` unless remote access is needed. If you bind
  `0.0.0.0`, use a strong API key (16+ characters), a firewall and, ideally,
  a TLS reverse proxy.
- Never commit `.env`, API keys or the contents of `strata-data/`.

## Troubleshooting

**The container exits with a GPU/engine error**

Check that the GPU is visible to Docker and that the toolkit is installed:

```sh
nvidia-smi
docker run --rm --gpus all nvidia/cuda:12.4.0-base-ubuntu22.04 nvidia-smi
docker compose logs strata
```

Make sure `STRATA_GPU_ID` matches a GPU index from `nvidia-smi`.

**Health stays `starting` for a long time**

This is expected during the first download and model load. Follow progress
with `docker compose logs -f strata`.

**Container is killed (exit 137) or the host runs out of memory**

The default 3090 preset is memory-hungry. Lower `STRATA_CONTEXT` or
`STRATA_PARALLEL`, reduce the conversation cache in `compose.yaml`, or add
host RAM.

**Permission errors under `strata-data/`**

The container runs as root and creates files owned by root. If your user
needs access, run `sudo chown -R "$USER:$USER" strata-data`.

## License

No license file is included in this repository. The Strata engine and model
weights are distributed under their own respective licenses.
