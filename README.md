# Qwen4-35B-A3B on Strata (RTX 3090)

Docker setup for serving **Qwen4-35B-A3B (UD-IQ4_XS)** or experimental **Swift-Qwen4-35B-A3B (Unsloth-based or GSQ-RCO)** locally with
[Strata](https://github.com/Niko1221/Strata) on an NVIDIA RTX 3090.

The container exposes an OpenAI-compatible API (and an Anthropic-compatible
endpoint), uses MTP drafting, int8 KV cache and a 262k-token context by
default, and keeps all models and runtime state in a local `./strata-data`
volume that is never committed to Git.

## What's inside

| File | Purpose |
| --- | --- |
| `Dockerfile` | Builds the image: Shared Strata 0.2.30 release, Control/q4_lite 0.1.79, generic startup-check engine 0.1.73. |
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

## Experimental Swift model

In your existing `.env`, set:

```dotenv
STRATA_MODEL_VARIANT=swift
STRATA_MODEL_QUANT=IQ4_XS
STRATA_PLE_QUANT=Q8_0
STRATA_MTP_SOURCE=embedded
STRATA_MTP_EXPERTS=native
STRATA_CONTEXT=262144
STRATA_VISION=on
```

Then run `docker compose up -d --build` and inspect
`docker compose logs -f strata`. The default (including existing .env files
without the new variable) remains Unsloth. Both profiles share the pinned
Strata v0.2.30 release, Control 0.1.79 and q4_lite 0.1.79 CUDA binaries.
The generic engine remains 0.1.73 from v0.2.25 solely for the upstream Docker
startup check; it is not the Qwen4 GGUF inference engine.

Swift supports these experimental combinations:

| Model quant | PLE choices |
| --- | --- |
| Q4_K_S, Q4_K_M, Q4_K_XL, IQ4_XS | IQ4_NL, Q5_1, Q8_0 |
| GSQ-RCO-IQ2_S, GSQ-RCO-IQ3_XXS, GSQ-RCO-IQ3_S | BF16, Q8_0 |

Without the two variables, the previous GSQ-RCO-IQ3_S/BF16 selection remains.
The downloader uses revision-pinned files from UkisAI's [Unsloth-based Swift](https://huggingface.co/ukisai/Swift-Qwen4-35B-A3B-GGUF)
or [GSQ-RCO Swift](https://huggingface.co/ukisai/Swift-Qwen4-35B-A3B-GSQ-RCO-GGUF).
For Q4_K_S/Q8_0 it fetches the model first shard and the standalone Swift Q8_0 engram table, not the bundled IQ4_NL second shard.
Vision uses the BF16 projector when enabled. The Swift image adjusts the local UD catalog's PLE kind to match the selected table.
Q4_K_S and Q4_K_M use the existing UD-Q4_K_XL local GGUF path as an experimental adapter (conservative memory estimate; the API model ID may reflect that catalog key).
Both UD and GSQ Swift profiles default to extracting MTP from the selected GGUF
(`blk.40`) using the bundled `qwen4_mtp_rt.py` converter.
`STRATA_MTP_SOURCE=embedded` and `STRATA_MTP_EXPERTS=native` preserve the
original routed expert blocks (dense tensors may be converted to runtime formats).
Choose `q8_0`, `iq4_nl`, or `q4_0` to requantize embedded experts.
`STRATA_MTP_SOURCE=upstream` uses the upstream Qwen BF16 preparation route
with fixed Q8_0 experts; use `native` (default placeholder) or `q8_0`.
`STRATA_MTP_SOURCE=off` explicitly disables MTP.
An explicit embedded conversion failure stops setup instead of silently
running without MTP. Run configuration and presets are isolated per MTP
selection; checkpoints and trunk packs remain shared. Embedded runtimes are
named by expert format. Changing MTP mode does not redownload the main weights.
The engine's ability to execute each custom combination remains to be tested.
Q4_K_S weights are about 21.1 GiB and Q8_0 PLE about 20.3 GiB in RAM; allow space for generated packs as well.
For this heavier quant, expert/KV offload may be necessary at 262K context.

Each quant/PLE combination has separate runtime state under
`strata-data/swift-profiles/<quant>-<ple>/`, preventing stale packs/configs.
The original `strata-data/swift/` is left intact but not automatically reused
(the first start of a new profile downloads its own files). Do not delete it
unless you no longer need it. Changing auxiliary source for an existing profile
requires moving that profile aside. Use an explicit API key to keep the same key
across profiles. The original Unsloth profile remains unchanged.

To switch back, set `STRATA_MODEL_VARIANT=unsloth` and run
`docker compose up -d --build`. Do not delete the data directory.

Swift uses the same context, KV, MTP, parallel and vision settings. The
262K + vision configuration and native MTP still require an actual GPU smoke
test; this is experimental integration, not a measured performance claim.
Check `/v1/models` for the served model ID; do not assume it matches the
Unsloth ID. See [upstream GSQ-RCO documentation](https://github.com/Niko1221/Strata/blob/main/docs/QWEN4_35B.md#14-ista-das-gsq-rco-files-iq2_s-iq3_xxs-iq3_s).

## Configuration

All variables live in `.env` (see `.env.example`):

| Variable | Default | Description |
| --- | --- | --- |
| `STRATA_MODEL_VARIANT` | `unsloth` | Model profile: unsloth or swift. |
| `STRATA_MODEL_QUANT` | `GSQ-RCO-IQ3_S` | Swift model quant only. |
| `STRATA_PLE_QUANT` | `BF16` | Swift PLE quant only; select Q8_0 for UD Q4_K_S. |
| `STRATA_MTP_SOURCE` | `embedded` | Swift only: embedded, upstream or off. |
| `STRATA_MTP_EXPERTS` | `native` | Swift embedded experts: native, q8_0, iq4_nl, q4_0. |
| `STRATA_SWIFT_AUX_REPO` | *(empty)* | Optional explicit compatible auxiliary repo for Swift. |
| `STRATA_GPU_ID` | `0` | NVIDIA GPU index used by the container (see `nvidia-smi`). |
| `STRATA_BIND` | `127.0.0.1` | Host bind address. Use `0.0.0.0` only with a strong API key and a firewall. |
| `STRATA_PORT` | `8080` | Host port for the API. |
| `STRATA_CONTEXT` | `262144` | Context window in tokens. |
| `STRATA_PARALLEL` | `1` | Simultaneous request slots (1–8). |
| `STRATA_VISION` | `off` | Vision mode: `off`, `on`, `gpu` or `cpu`. |
| `STRATA_API_KEY` | *(empty)* | Bearer token clients must send. Empty = generated and persisted in the volume. |
| `STRATA_VERSION` | `0.2.30` | Pinned upstream release tag (without v). |
| `STRATA_CONTROL_VERSION` | `0.1.79` | Control package in the selected release. |
| `STRATA_Q4_LITE_VERSION` | `0.1.79` | Qwen4 engine package in the selected release. |
| `STRATA_CUDA_VARIANT` | `cuda12` | Strata engine build: `cuda12` or `cuda13`. |

The 3090-specific engine settings (`DRAFTING=mtp`, `KV=int8`, `TUNE=skip`,
`PRESET=qwen4-3090`, PLE/conversation-cache tuning) are defined in
`compose.yaml`. Adjust them there for other GPUs or workloads.

## Generation defaults

Set any of the following in `.env` for either profile. Blank/unset values
preserve existing Strata defaults (including the model-card defaults and any
saved configuration). The Docker image applies nonblank values to the server's
in-memory run configuration at startup; it does not rewrite the saved JSONs.

```dotenv
STRATA_TEMPERATURE=0.7
STRATA_TOP_P=0.80
STRATA_TOP_K=20
STRATA_MIN_P=0.05
STRATA_REPETITION_PENALTY=1.05
STRATA_PRESENCE_PENALTY=0.0
STRATA_FREQUENCY_PENALTY=0.0
STRATA_PENALTY_LAST_N=
STRATA_SEED=
STRATA_REASONING_EFFORT=xhigh
```

| Variable | Accepted values |
| --- | --- |
| `STRATA_TEMPERATURE` | finite number >= 0 (0 = greedy) |
| `STRATA_TOP_P` | 0 < p <= 1 |
| `STRATA_TOP_K` | integer 1..64 |
| `STRATA_MIN_P` | 0..1 |
| `STRATA_REPETITION_PENALTY` | > 0 (1 = neutral) |
| `STRATA_PRESENCE_PENALTY` | >= 0 (0 = neutral) |
| `STRATA_FREQUENCY_PENALTY` | >= 0 (0 = neutral) |
| `STRATA_PENALTY_LAST_N` | nonnegative integer |
| `STRATA_SEED` | positive integer |
| `STRATA_REASONING_EFFORT` | none/off, low, medium, high, xhigh (max alias) |

Precedence: explicit API request > Strata shared Chat settings > run-config
defaults overlaid by environment > model-card/engine defaults. The upstream
server validates the resulting configuration; malformed numeric environment
values fail early. Non-greedy sampling can affect speculative decoding speed
and acceptance. These are defaults, not forced request parameters. A single
set applies to both thinking and non-thinking requests; leave fields blank
to retain Strata's mode-specific defaults.

After the first image rebuild, changing generation defaults only requires
`docker compose up -d` to recreate the container (not rebuild the image).
See the server startup log for the applied environment overrides.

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

## RTX 3090 / Ampere tuning

The official CUDA release includes SM86 code. The upstream NVIDIA tuning
tables for SM86/89/120 apply to q4_lite; no local SM86-only fork or manual
kernel overrides were present in the previous Dockerfile. Both profiles
retain INT8 KV, 262144 default context, native MTP selection, the 3090 preset
and RAM-resident PLE. Do not force Blackwell-specific kernels on Ampere.
See [upstream CUDA build configuration](https://github.com/Niko1221/Strata/blob/v0.2.30/engine/cmake/backends/cuda.cmake)
and [Qwen4 tuning notes](https://github.com/Niko1221/Strata/blob/v0.2.30/docs/QWEN4_35B.md).
The new main-route selection in 0.2.30 concerns proprietary .strata tiers;
this project uses GGUF. Actual throughput and GPU memory must be measured
on the target RTX 3090 before claiming parity.

## Operations

```sh
docker compose logs -f strata     # follow startup, downloads and requests
docker compose ps                 # health status
docker compose down               # stop and remove the container
docker compose build --no-cache   # rebuild after changing the Dockerfile
```

To update Strata, set the three compatible version variables in `.env` and rebuild.
The build validates upstream SHA-256 checksums and fails if the scoped Control
patches no longer match. Model files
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
