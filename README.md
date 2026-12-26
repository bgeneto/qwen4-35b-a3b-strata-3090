# Qwen4-35B-A3B on Strata (RTX 3090)

Docker setup for serving **Qwen4-35B-A3B (UD-IQ4_XS)**, experimental **Swift-Qwen4-35B-A3B (Unsloth-based or GSQ-RCO)**, or experimental **ThinkingCap-Qwen4-35B-A3B (GGUF or RCO-GGUF)** locally with
[Strata](https://github.com/Niko1221/Strata) on an NVIDIA RTX 3090.

The container exposes an OpenAI-compatible API (and an Anthropic-compatible
endpoint), uses MTP drafting, int8 KV cache and a 262k-token context by
default, and keeps all models and runtime state in a local `./strata-data`
volume that is never committed to Git.

## What's inside

| File | Purpose |
| --- | --- |
| `Dockerfile` | Builds the image: Shared Strata 0.2.37 release, Control 0.1.89, q4_lite 0.1.89, generic startup-check engine 0.1.84 (from `v0.2.34`). |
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
Strata v0.2.37 release, Control 0.1.89 and q4_lite 0.1.89 CUDA binaries.
The generic engine remains 0.1.84 from v0.2.34 solely for the upstream Docker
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

Swift uses the same context, KV, MTP, parallel and vision settings. `IQ4_XS` +
`Q8_0` at `262K` context with vision and embedded native MTP has been GPU
smoke-tested and benchmarked on RTX 3090 (see
[RTX 3090 / Ampere tuning](#rtx-3090--ampere-tuning) below); other custom quant
combinations remain experimental. Check `/v1/models` for the served model ID; do
not assume it matches the Unsloth ID. See
[upstream GSQ-RCO documentation](https://github.com/Niko1221/Strata/blob/main/docs/QWEN4_35B.md#14-ista-das-gsq-rco-files-iq2_s-iq3_xxs-iq3_s).

## Experimental ThinkingCap model

`STRATA_MODEL_VARIANT=thinkingcap` supports both BottleCap AI's
[ThinkingCap-Qwen4-35B-A3B-GGUF](https://huggingface.co/bottlecapai/ThinkingCap-Qwen4-35B-A3B-GGUF)
and [ThinkingCap-Qwen4-35B-A3B-RCO-GGUF](https://huggingface.co/bottlecapai/ThinkingCap-Qwen4-35B-A3B-RCO-GGUF)
with isolated runtime state under `strata-data/thinkingcap-profiles/<quant>-<ple>/`:

| Source repo | Model quants | PLE choices |
| --- | --- | --- |
| `ThinkingCap-Qwen4-35B-A3B-GGUF` | `IQ3_XXS`, `IQ3_S`, `Q3_K_XL`, `IQ4_XS`, `IQ4_NL`, `Q4_K_S`, `Q4_K_M`, `Q4_K_XL`, `Q5_K_S`, `Q5_K_M`, `Q5_K_XL`, `Q6_K`, `Q6_K_XL`, `Q8_0` | `IQ4_NL`, `Q5_1`, `Q8_0`, `BF16` |
| `ThinkingCap-Qwen4-35B-A3B-RCO-GGUF` | `RCO-IQ2_S`, `RCO-Q2_K_XL`, `RCO-IQ3_XXS`, `RCO-IQ3_S`, `RCO-Q3_K_XXS`, `RCO-Q3_K`, `RCO-Q3_K_XL`, `RCO-Q4_K_S` (`GSQ-RCO-*` aliases accepted) | `IQ4_NL`, `Q5_1`, `Q8_0`, `BF16` |

Example `.env` selections (defaults are `RCO-Q4_K_S` + `BF16`):

```dotenv
# RCO-Q4_K_S + BF16 PLE (from ThinkingCap-Qwen4-35B-A3B-RCO-GGUF)
STRATA_MODEL_VARIANT=thinkingcap
STRATA_MODEL_QUANT=RCO-Q4_K_S
STRATA_PLE_QUANT=BF16
STRATA_MTP_SOURCE=embedded
STRATA_MTP_EXPERTS=native

# RCO-Q4_K_S + Q8_0 PLE (auto-pulls Q8_0 shard 2 from ThinkingCap-Qwen4-35B-A3B-GGUF)
# STRATA_MODEL_QUANT=RCO-Q4_K_S
# STRATA_PLE_QUANT=Q8_0

# Standard UD-style Q4_K_M or IQ4_XS + Q8_0 PLE
# STRATA_MODEL_QUANT=Q4_K_M
# STRATA_PLE_QUANT=Q8_0
# STRATA_MODEL_QUANT=IQ4_XS
# STRATA_PLE_QUANT=Q8_0
```

Then run `docker compose up -d --build` and inspect `docker compose logs -f strata`.
Both `mmproj-ThinkingCap-Qwen4-35B-A3B-f16.gguf` (`100%` vision across all 4 `llm-quickbench`
runs) and embedded native MTP (`blk.40`, including `Q5_K` on `IQ4_XS`) are verified passing on
RTX 3090 (`cuda13`, Strata `0.2.37`). See
[ThinkingCap-Qwen4-35B-A3B (`RCO-Q4_K_S` + `Q8_0` PLE)](#thinkingcap-qwen4-35b-a3b-rco-q4_ks--q8_0-ple)
below for measured speed/quality results and the recommended champion `.env`.

## Configuration

All variables live in `.env` (see `.env.example`):

| Variable | Default | Description |
| --- | --- | --- |
| `STRATA_MODEL_VARIANT` | `unsloth` | Model profile: `unsloth`, `swift`, or `thinkingcap`. |
| `STRATA_MODEL_QUANT` | `GSQ-RCO-IQ3_S` (`RCO-Q4_K_S` for ThinkingCap) | Swift or ThinkingCap model quant. |
| `STRATA_PLE_QUANT` | `BF16` | Swift or ThinkingCap PLE quant (`IQ4_NL`, `Q5_1`, `Q8_0`, `BF16`). |
| `STRATA_MTP_SOURCE` | `embedded` | Swift / ThinkingCap: `embedded`, `upstream`, or `off`. |
| `STRATA_MTP_EXPERTS` | `native` | Swift / ThinkingCap embedded experts: `native`, `q8_0`, `iq4_nl`, `q4_0`. |
| `STRATA_SWIFT_AUX_REPO` | *(empty)* | Optional explicit compatible auxiliary repo for Swift. |
| `STRATA_THINKINGCAP_AUX_REPO` | *(empty)* | Optional explicit compatible auxiliary repo for ThinkingCap. |
| `STRATA_GPU_ID` | `0` | NVIDIA GPU index used by the container (see `nvidia-smi`). |
| `STRATA_BIND` | `127.0.0.1` | Host bind address. Use `0.0.0.0` only with a strong API key and a firewall. |
| `STRATA_PORT` | `8080` | Host port for the API. |
| `STRATA_CONTEXT` | `262144` | Context window in tokens. |
| `STRATA_PARALLEL` | `1` | Simultaneous request slots (1–8). |
| `STRATA_VISION` | `off` | Vision mode: `off`, `on`, `gpu` or `cpu`. |
| `STRATA_API_KEY` | *(empty)* | Bearer token clients must send. Empty = generated and persisted in the volume. |
| `STRATA_DRAFTING` | `mtp` | Drafting mode: `mtp`, `dflash2`, `auto`, or `off`. |
| `STRATA_PLE` | *(empty)* | Optional PLE table override (`default`, `bf16`, `q4`, `q8`); `bf16` is 40.96 GB on supported GSQ-RCO builds. |
| `STRATA_VERSION` | `0.2.44` | Upstream app release (without v); also selects the entrypoint scripts. Managed by `scripts/update-strata.sh`. |
| `STRATA_CONTROL_VERSION` | `0.1.96` | Control package version. Managed by `scripts/update-strata.sh`. |
| `STRATA_CONTROL_RELEASE_VERSION` | `0.2.44` | Release tag holding the Control archive. |
| `STRATA_Q4_LITE_VERSION` | `0.1.94` | Qwen4 (`q4_lite`) engine package version. |
| `STRATA_Q4_LITE_RELEASE_VERSION` | `0.2.42` | Release tag holding the `q4_lite` archive (may be older than `STRATA_VERSION`). |
| `STRATA_ENGINE_VERSION` | `0.1.94` | General engine package version (used by the upstream startup check). |
| `STRATA_ENGINE_RELEASE_VERSION` | `0.2.42` | Release tag holding the general engine archive. |
| `STRATA_MIN_NVIDIA_DRIVER` | *(empty)* | Oldest host NVIDIA driver the engine accepts; the container refuses to start below it. The package's own `engine-component.json` value wins when present. |
| `STRATA_MODEL` | `UD-IQ4_XS` | Model build for the default profile (e.g. `UD-IQ4_XS`, `GSQ-RCO-Q4_K_S`, `GSQ-RCO-Q3_K_XL`, `GSQ-RCO-Q3_K`). |
| `STRATA_PRESET` | `qwen4-3090` | Saved preset name (use a separate name when switching models). |
| `STRATA_PLE_IO` | `ram` | PLE table I/O mode: `ram` (64–128 GB host RAM), `direct`, or `auto` / `mmap` (32 GB hosts). |
| `STRATA_DATA_DIR` | `./strata-data` | Host dir for POSIX runtime state/config (keep on Linux ext4 on WSL2). |
| `STRATA_MODELS_DIR` | `${STRATA_DATA_DIR}/Strata-data` | Host dir for heavy weights/packs/caches (can point to another drive on WSL2). |
| `STRATA_MTP_2TIER_VOCAB` | `1` | Enable 2-tier MTP draft head (40K English/code Tier 0, 106K CJK Tier 1) with `draft_vocab.bin`. |
| `STRATA_MTP_SPEC` | *(empty)* | Optional MTP draft depth `1..8` (blank = Strata default `3`; `4` beat `303.66` on `GSQ-RCO-Q4_K_S`). |
| `STRATA_SPEC_ADAPT_SM86` | *(empty)* | Optional SM86 adaptive spec depth controller (`1` to enable). |
| `STRATA_SPEC_COST` | *(empty)* | Optional cost-aware spec depth controller (`1` to enable). |
| `STRATA_EXTRA_SET` | *(empty)* | Extra space-separated `strata launch --set KEY=VALUE` flags (e.g. `mmap-experts=on kv-resident=0`). |
| `STRATA_CUDA_VARIANT` | `cuda12` | Strata engine build: `cuda12` or `cuda13`. |

### Updating Strata components

The component versions above are not meant to be edited by hand. Run
`scripts/update-strata.sh` to read upstream's update feed
(`strata-feed.json` of the latest release), resolve the newest published
packages for `linux-x86_64` and your `STRATA_CUDA_VARIANT`, and write the
resulting pins into `.env` (a `.env.bak` backup is kept). Docker still receives
explicit versions, so the layer cache is invalidated exactly when a version
changes and the image tag shows the real versions.

```bash
scripts/update-strata.sh --check      # print old -> new; exit 10 if updates exist
scripts/update-strata.sh --dry-run    # print old -> new, write nothing
scripts/update-strata.sh              # update .env
scripts/update-strata.sh --build      # update .env, then docker compose build
```

The script stops without writing anything when the feed has no package for your
CUDA variant, when the `q4_lite` engine does not support `STRATA_REQUIRE_ARCH`
(default `sm_86`, the RTX 3090) or when it needs a newer Control than the one
published. Other options: `--env-file PATH`, `--feed FILE` and the
`STRATA_FEED_URL` variable. The CUDA variant itself is never changed. Use
`cuda13` with NVIDIA driver 580.65+ and `cuda12` with 575.51+.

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

The official `strata-q4-lite 0.1.89` CUDA binary includes SM86 code and **enables two
RTX 3090 optimization suites by default**:
- `STRATA_SM86_PERF` (31 Ampere speed switches on by default in `0.1.89`, up from 19 in `0.1.84`; measured **+7.4% to +18.2%** vs `=0`).
- `STRATA_RTX30_Q4_EXACT=1` (auto-enabled by Strata Control `0.2.36+` on single 20+ GiB `sm_86` cards; measured **+2.8% to +3.8%** vs `=0`). Do not pass empty-string `STRATA_RTX30_Q4` or `STRATA_RTX30_Q4_EXACT` env vars, as key presence overrides Control's auto-default.

On top of those defaults, this repo enables the lossless **2-tier quantized MTP draft head**
(`--mtp-draft-vocab /opt/strata/terminal/data/draft_vocab.bin`, `--mtp-q4 head`, `STRATA_MTP_2TIER_VOCAB=1`),
equivalent to Wave 6 of `nemochonk-strata-3090`. It keeps full CJK coverage while drafting English/code
over a 40,525-token Q4_0 head (`44.5 MiB` read/step vs `417 MiB` full `Q6_K`), leaving the target
`Q6_K` verifier untouched.

Measured on RTX 3090 (`UD-IQ4_XS`, 10,240/10,240 experts in VRAM, 64K ctx, INT8 KV, `--batch 2`, vision CPU):

| Workload | Baseline `0.2.36` | Champion (`2-tier + mtp-q4=head`) | Delta |
| --- | ---: | ---: | ---: |
| `B1_greedy` | 223.71 tok/s | **240.03 tok/s** | **+7.3%** |
| `B2a_sampled_07` | 206.68 tok/s | **250.12 tok/s** | **+21.0%** |
| `B2b_sampled_10` | 209.97 tok/s | **235.59 tok/s** | **+12.2%** |
| `B3_coding_greedy` | 271.67 tok/s | **303.66 tok/s** | **+11.8%** |
| `B3_coding_sampled` | 258.84 tok/s | **292.35 tok/s** | **+12.9%** |

### ISTA-DASLab `GSQ-RCO-Q4_K_S` (4.5 bpw K-quant)

To run ISTA-DASLab's scalar K-quant build (natively supported in Strata `0.2.36`) with its own
embedded `Q4_K/Q4_K` MTP draft layer (`541 MiB` vs `926 MiB` for `UD-IQ4_XS`'s `Q8_0/Q8_0`):

```dotenv
STRATA_MODEL=GSQ-RCO-Q4_K_S
STRATA_PRESET=qwen4-3090-gsq-q4ks
STRATA_PLE_IO=ram    # use mmap/direct on 32 GB hosts
# Optional on WSL2: keep weights on another drive while keeping POSIX 0700 state on ext4
# STRATA_MODELS_DIR=/mnt/t/qwen4-strata-data/Strata-data
```

Measured on RTX 3090 (`GSQ-RCO-Q4_K_S`, 10,240/10,240 experts in VRAM at `15.78 GiB`, 64K ctx, INT8 KV):

| Config | Free VRAM | `B1_greedy` | `B2a_sampled_07` | `B2b_sampled_10` | `B3_coding_greedy` | `B3_coding_sampled` |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Baseline (`0.2.36`, `ple-io=mmap`) | 1,648 MiB | 238.84 | 156.58* | 164.52* | 275.08 | 224.84* |
| Wave 1 (`2-tier + mtp-q4=head`, `ple-io=mmap`) | 1,648 MiB | 251.38 | 167.48* | 174.15* | 281.65 | 232.32* |
| Wave 4 (`ple-io=ram` + `mmap-experts=on`, 40 GB WSL) | 1,648 MiB | 251.60 | 201.60 | 206.68 | 281.47 | 255.41 |
| Wave 5 (`+ kv-resident=0`) | 1,562 MiB | **252.35** | 223.32 | **228.83** | 279.98 | 280.03 |
| **Wave 6E (`+ --spec 4 + ADAPT_SM86 + SPEC_COST`)** | **1,558 MiB** | **245.28** | **232.86** | **227.93** | **308.69** | **302.95** |
| Wave 6F (`--spec 5 + ADAPT_SM86 + SPEC_COST`, `PARALLEL=1`) | **2,176 MiB** | 236.13 | 211.44 | 205.48 | **313.80** | 282.53 |

*\*On 32 GB hosts using `ple-io=mmap` over WSL2 9P, sampled runs stall on uncached 21 GB `Q8_0` PLE page faults. Upgrading WSL to 40 GB RAM with `STRATA_PLE_IO=ram` and `mmap-experts=on` eliminates those stalls.*

Opt-in Wave 6E recipe (**308.69 tok/s** coding greedy, **302.95 tok/s** coding sampled — beats `UD-IQ4_XS` on both coding metrics; use `kv-resident=0` only at `<= 64K` context):

```dotenv
STRATA_MODEL=GSQ-RCO-Q4_K_S
STRATA_PRESET=qwen4-3090-gsq-q4ks
STRATA_PLE_IO=ram
STRATA_EXTRA_SET="mmap-experts=on kv-resident=0"
STRATA_MTP_SPEC=4
STRATA_SPEC_ADAPT_SM86=1
STRATA_SPEC_COST=1
```

### Swift-Qwen4-35B-A3B (`IQ4_XS` + `Q8_0` PLE)

Measured on RTX 3090 (`cuda13`, Strata `0.2.36`, native WSL ext4 storage, `21.8 GB` `Q8_0` PLE locked in RAM in **4.3 s**, `10,240/10,240` experts resident in VRAM, `native` `Q5_K/Q5_K` embedded MTP at `637 MiB`, 2-tier `mtp-q4=head`, `PARALLEL=2`, `VISION=on`, `temp=0.2` production cases included):

| Config | Ctx | Eng VRAM free | `B1_greedy` | `B2a_0.7` | `B2b_1.0` | `B3_coding_g` | `B3_coding_s` | **Avg5** | `B4_p` (`0.2`) | `B5_p` (`0.2`) | **Avg7** |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Baseline (`--spec 3`, full head) | 64K | 1,686 MiB | 254.81 | 226.86 | 224.71 | 283.29 | 281.77 | 254.29 | 227.13 | 282.58 | 254.45 |
| **`wave3c` (`--spec 5` + adapt)** | **64K** | **1,308 MiB** | **263.67** | **252.06** | **240.93** | 330.75 | 320.61 | **281.60** | 258.11 | **327.15** | **284.75** |
| **`wave5` (`--spec 5` + adapt)** | **262K** | **894 MiB** | 259.37 | 240.87 | 239.99 | **334.33** | **320.64** | **279.04** | **265.42** | 326.63 | **283.89** |
| `wave5b` (`q4_0` + `kv-resident=0`)* | 262K | 708 MiB | 156.45 | 176.71 | 167.55 | 181.46 | 212.06 | 178.85 | 168.19 | 214.85 | 182.47 |

*\*Do **not** set `kv-resident=0` at `STRATA_CONTEXT=262144`: it shrinks the expert cache from `10,240` to `7,618` slots (`12.09 GiB`) and collapses throughput by `-35.7%`.*

Champion `.env` additions for Swift `IQ4_XS` + `Q8_0` at `262K` (**+6.5% Avg5** vs `UD-IQ4_XS`, **+6.8% Avg5** vs `GSQ-RCO-Q4_K_S`):

```dotenv
STRATA_MODEL_VARIANT=swift
STRATA_MODEL_QUANT=IQ4_XS
STRATA_PLE_QUANT=Q8_0
STRATA_MTP_SOURCE=embedded
STRATA_MTP_EXPERTS=native
STRATA_MTP_2TIER_VOCAB=1
STRATA_MTP_SPEC=5
STRATA_SPEC_ADAPT_SM86=1
STRATA_SPEC_COST=1
STRATA_PLE_IO=ram
STRATA_EXTRA_SET="mmap-experts=on"
```

See [docs/plans/2026-12-21-swift-iq4xs-3090-optimizations/progress.md](docs/plans/2026-12-21-swift-iq4xs-3090-optimizations/progress.md) for all 12 waves (including `q4_0` and `iq4_nl` MTP quants, `--spec 4`/`6`, and fixed vs adaptive `--spec 5`).

### ThinkingCap-Qwen4-35B-A3B (`RCO-Q4_K_S` + `Q8_0` PLE)

Measured on RTX 3090 (`cuda13`, Strata `0.2.37`, `q4_lite 0.1.89`, `39 GiB` host RAM, `Q8_0` PLE in RAM via `STRATA_PLE_IO=ram`, `mmap-experts=on`, `262K` ctx, `PARALLEL=2`, `VISION=on` with `f16` projector, embedded native MTP, 2-tier `mtp-q4=head`, `llm-quickbench` `quick` profile, 67 items, seed 2027, `effort=xhigh`):

| Config | T | Smoke | `B1_g` / `B3_g` / `B3_s` (`q4_bench_suite`) | Score | Strict % | Wall s | Output tok (vs Swift / GSQ) | Decode med tok/s |
| --- | ---: | ---: | --- | ---: | ---: | ---: | ---: | ---: |
| **`RCO-Q4_K_S + Q8_0`** (`--spec 4`) | **0.6** | **8/8** | 123.0 / 129.4 / 135.5 *(cold)* | **93.2** | **88.1%** | **309.6** | 73,203 (**−14.4%** / **−17.4%**) | **331.4** *(warm)* |
| **`RCO-Q4_K_S + Q8_0`** (`--spec 4`) | **1.0** | **8/8** | 123.0 / 129.4 / 135.5 *(cold)* | **95.3** | **89.6%** | 522.7 | 87,547 (+2.4% / −1.2%) | 196.3 |
| `IQ4_XS + Q8_0` (`--spec 5`) | 0.6 | 8/8 | **246.4** / **313.8** / **283.7** | 92.3 | 86.6% | 354.9 | **71,345** (−16.6% / −19.5%) | 250.8 |
| `IQ4_XS + Q8_0` (`--spec 5`) | 1.0 | 8/8 | **246.4** / **313.8** / **283.7** | 88.3 | 80.6% | 315.9 | 74,201 (−13.2% / −16.3%) | 292.4 |
| *Ref: Swift `IQ4_XS + Q8_0` (n=4)* | 1.0 | — | — | *93.75 ± 1.94* | *87.7%* | *740.6* | *85,495* | *155.8* |
| *Ref: ISTA-DASLab `GSQ-RCO-Q4_K_S` (n=4)* | 0.6 | — | — | *92.98 ± 1.88* | *86.2%* | *657.9* | *88,649* | — |

**Key findings:**
- **`RCO-Q4_K_S + Q8_0` wins on both quality and warm wall time.** `T=0.6` is the recommended daily driver (`93.2`, `331.4 tok/s` warm decode median, `309.6 s` wall — >2× faster end-to-end than Swift/GSQ with 14.4–17.4% fewer output tokens); `T=1.0` hits the highest single-run score (`95.3` / `89.6%` strict).
- **Skip `IQ4_XS + Q8_0`:** despite fast cold-start VRAM residency (`22.9 / 24.6 GiB`), quality drops noticeably (`88.3` at `T=1.0`, `92.3` at `T=0.6`), matching BottleCap AI's own note that `IQ4_XS` is their weakest 4-bit quant.
- **Vision & MTP verified:** `0` errors, `0` truncations, and **`100.0%` vision** across all 4 runs (`mmproj-ThinkingCap-Qwen4-35B-A3B-f16.gguf`); `RCO-Q4_K_S` spills ~30% of experts to OS page cache on 24 GB VRAM (cold first request ~120–135 tok/s before warming to ~200–330 tok/s). Note: ThinkingCap rows are `n=1` per temp vs `n=4` for Swift/GSQ.

Champion `.env` additions for ThinkingCap `RCO-Q4_K_S` + `Q8_0` at `262K` (also persisted at `quality-optimization/env.thinkingcap-quality-best`):

```dotenv
STRATA_MODEL_VARIANT=thinkingcap
STRATA_MODEL_QUANT=RCO-Q4_K_S
STRATA_PLE_QUANT=Q8_0
STRATA_MTP_SOURCE=embedded
STRATA_MTP_EXPERTS=native
STRATA_MTP_2TIER_VOCAB=1
STRATA_MTP_SPEC=4
STRATA_SPEC_ADAPT_SM86=1
STRATA_SPEC_COST=1
STRATA_PLE_IO=ram
STRATA_EXTRA_SET="mmap-experts=on"
STRATA_TEMPERATURE=0.6    # daily driver; use 1.0 for peak single-run quality (95.3)
STRATA_TOP_P=0.95
STRATA_TOP_K=20
STRATA_MIN_P=0.0
STRATA_REPETITION_PENALTY=1.0
STRATA_REASONING_EFFORT=xhigh
```

See [quality-optimization/RESULTS.md](quality-optimization/RESULTS.md#thinkingcap-qwen4-35b-a3b-runs) for full per-category tables and links to the saved JSON/MD/HTML reports.

### Strata `0.2.37` / `0.1.89` (`31` SM86 switches + `STRATA_SLOT_GDN_ELASTIC`)

`q4_lite 0.1.89` increases default Ampere `sm_86` speed switches from 19 to **31** and adds `STRATA_SLOT_GDN_ELASTIC` (at `64K`, 2 slot sessions dropped from `1,436 MiB` to **`164 MiB`**). Measured on RTX 3090 (`cuda13`, `PARALLEL=2`, `VISION=on`, `8/8` smoke):

| Run | Ctx | `B1_greedy` | `B3_coding_g` | `B3_coding_s` | **Avg5** | **Avg7** |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Swift `IQ4_XS` + `Q8_0` (`0.2.36`, `--spec 5` + adapt) | 64K | 263.67 | 330.75 | **320.61** | **281.60** | **284.75** |
| **Swift `IQ4_XS` + `Q8_0` (`0.2.37`, `--spec 5` + adapt)** | **64K** | **264.27** | **347.47** (+5.1%) | 313.23 | 281.34 | 281.21 |
| `GSQ-RCO-Q4_K_S` (`0.2.36`, `--spec 4` + adapt) | 64K | 245.28 | 308.69 | **302.95** | 263.54 | — |
| **`GSQ-RCO-Q4_K_S` (`0.2.37`, `--spec 4` + adapt)** | **64K** | **259.17** (+5.7%) | **332.29** (+7.6%) | 299.99 | **266.33** | **266.36** |

> **Upstream `0.1.89` DFlash 2 note ([Niko1221/Strata#10709](https://github.com/Niko1221/Strata/issues/10709)):** `RadixArk/Qwen4-35B-A3B-Dflash2` packs to exact `405,419,008 B`, but `drafting.QWEN4_PACK_SHA256` (`0396fbc9...`) mismatches the produced SHA-256 (`b7db0283...`), causing `0.1.89` to delete the pack and fall back to MTP `--spec 3`. Keep `STRATA_DRAFTING=mtp` until upstream updates the hash.

> **Optional `STRATA_PLE=bf16` on `GSQ-RCO-Q4_K_S`:** replaces the `21.76 GB` `Q8_0` PLE table with the `40.96 GB` full-precision `BF16` table (`-5.3%` golden KL vs `BF16` across all text tasks, `0 MiB` extra VRAM, ~`0%` decode cost when kept in RAM on 96–128 GB hosts). Avoid `ple-io=ram` on 32–40 GB hosts.

See [docs/plans/2026-12-21-strata-0237-dflash2-3090/progress.md](docs/plans/2026-12-21-strata-0237-dflash2-3090/progress.md) for full tables, the Swift `262K` check (`10,239/10,240` experts, `Avg7=255.33`), and ready-to-paste `v0.2.37` `.env` configs.

### Measured and not adopted

| Option | Result on RTX 3090 | Reason dropped |
| --- | --- | --- |
| `STRATA_RTX30_Q4=1` (fast mode) | **-13.1% to -40.4%** | Severe throughput regression vs `STRATA_RTX30_Q4_EXACT=1` |
| `--mtp-q4 proj` | `-5.8%` `B1`, `+21 MiB` VRAM | Loads Q4_0 copies alongside dense tensors; lowers greedy acceptance |
| `STRATA_SPEC_PROB=1` (`gate=top`) | `+3.2%` `B2a`, `-1.7%` `B3_s` | Below `+5%` gate (stock `0.1.84` already drafts on `temp > 0`) |
| `STRATA_SPEC_COUPLED=1` + `GUMBEL=1` | `-2.9%` `B2a`, `-4.4%` `B3_s` | Net regression on sampled prose and coding |
| `STRATA_Q4_ARCH*` | `±0.5%` | No measurable gain over default `SM86_PERF` + `RTX30_Q4_EXACT` |
| `nemochonk` Waves 2–5 | Already built-in / N/A | GPU sampler & INT8 KV are default ON; `q4_lite` GDN uses zero-snapshot replay; dynamic window 8→16 hurt 3090 |

See [upstream CUDA build configuration](https://github.com/Niko1221/Strata/blob/v0.2.37/engine/cmake/backends/cuda.cmake),
[Qwen4 tuning notes](https://github.com/Niko1221/Strata/blob/v0.2.37/docs/QWEN4_35B.md),
[docs/plans/2026-12-20-q4-3090-optimizations/plan.md](docs/plans/2026-12-20-q4-3090-optimizations/plan.md), and
[docs/plans/2026-12-21-strata-0237-dflash2-3090/progress.md](docs/plans/2026-12-21-strata-0237-dflash2-3090/progress.md).

## Operations

```sh
docker compose logs -f strata     # follow startup, downloads and requests
docker compose ps                 # health status
docker compose down               # stop and remove the container
docker compose build --no-cache   # rebuild after changing the Dockerfile
```

To update Strata, run `scripts/update-strata.sh --build` (or update the pinned version variables in `.env` and rebuild).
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

**`failed to fulfil mount request: open /usr/lib/x86_64-linux-gnu/libnvidia-*.so.*: no such file or directory`**

After an NVIDIA driver upgrade or reinstall on Linux, stale `ldconfig` or CDI
caches can make the NVIDIA Container Toolkit try to mount missing driver
libraries (for example `libnvidia-fbc.so.<version>`). Refresh the linker cache,
regenerate the CDI spec if present, and restart Docker:

```sh
sudo ldconfig
[ -f /etc/cdi/nvidia.yaml ] && sudo nvidia-ctk cdi generate --output=/etc/cdi/nvidia.yaml
sudo rm -f /var/run/cdi/nvidia.yaml
sudo systemctl restart docker
```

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
