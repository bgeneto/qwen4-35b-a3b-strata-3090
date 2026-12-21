# Plan: Strata 0.2.36 Upgrade & RTX 3090 Optimization Audit/Benchmarking (`qwen4-35b-a3b-strata-3090`)

- **Status:** `done`
- **Created:** 2026-12-20
- **Branch:** `plan/q4-3090-optimizations` (from `main` `14f0a83`)
- **Target Repo:** `bgeneto/qwen4-35b-a3b-strata-3090`
- **Strata Target:** `v0.2.36` (`strata-control 0.1.87`, `strata-q4-lite 0.1.84` from release `v0.2.34`)
- **Reference Audit:** [`bgeneto/nemochonk-strata-3090` (`2026-12-20-ncx-ornith3090-optimizations`)](https://github.com/bgeneto/nemochonk-strata-3090/tree/main/docs/plans/2026-12-20-ncx-ornith3090-optimizations)

---

## 1. Hardware Profile & Context

| Component | Local Dev Host |
| --- | --- |
| **GPU** | NVIDIA GeForce RTX 3090 (`sm_86`, 24,576 MiB VRAM, driver `621.47`) |
| **RAM** | 31 GiB total / 29 GiB available (8 GiB swap) |
| **Disk** | 1,007 GB total / 677 GB free (`/dev/sdf`) |
| **Default Profile (`.env`)** | `STRATA_MODEL_VARIANT=unsloth`, `STRATA_CUDA_VARIANT=cuda13`, `STRATA_CONTEXT=65536`, `STRATA_PARALLEL=2`, `STRATA_VISION=on`, `STRATA_TEMPERATURE=0.0`, `STRATA_REASONING_EFFORT=xhigh` |

> **Note:** `README.md` recommends 64–128 GB host RAM when `ple-io=ram` and `conversation-cache-mib=16384` are enabled. Monitor RAM usage closely during the first run on this 31 GiB host.

---

## 2. Exact Strata `v0.2.36` Component Versions

From `https://github.com/Niko1221/Strata/releases/download/v0.2.36/strata-feed.json`:

| Variable | Old (`v0.2.30`) | New (`v0.2.36`) | Release Tag Asset Source |
| --- | --- | --- | --- |
| `STRATA_VERSION` | `0.2.30` | `0.2.36` | `v0.2.36` (`entrypoint.sh`, `healthcheck.sh`, `strata-wrapper.sh`) |
| `STRATA_CONTROL_VERSION` | `0.1.79` | `0.1.87` | `v0.2.36` (`strata-control-0.1.87-linux-x86_64.tar.gz`) |
| `STRATA_Q4_LITE_VERSION` | `0.1.79` | `0.1.84` | **`v0.2.34`** (`strata-q4-lite-0.1.84-linux-x86_64-cuda-{cuda12,cuda13}.tar.gz`) |
| `STRATA_Q4_LITE_RELEASE_VERSION` | *(shared)* | `0.2.34` | New arg/env because `0.1.84` is published under `v0.2.34` |

There are **0 changes** to `engine/src/q4lite/` or `tools/docker/` between `v0.2.34` and `v0.2.36`.

---

## 3. Audit: `nemochonk-strata-3090` Waves 1–6 vs Strata `q4_lite 0.1.84`

In Strata `0.2.34`/`0.2.36`, `strata-q4-lite-0.1.84` ships the **main `strata` engine** compiled for the `q4_lite` geometry (40 layers: 30 GDN + 10 QSA, 256 experts top-8, 1 MTP layer, PLE table) — **not** the `ncx` engine used by NemoChonk. The C++ patches in `nemochonk-strata-3090/patches-ncx/` therefore do **not** apply 1:1. Instead, most equivalents are already built into `strata-q4-lite 0.1.84`:

| Nemochonk Wave | Optimization | Status in `q4_lite 0.1.84` | Plan Action |
| --- | --- | --- | --- |
| **Wave 1 (`#1`)** | Lossless non-greedy speculative rejection sampling (`temp > 0`) | **Built-in, opt-in** via `STRATA_SPEC_PROB=1`, `STRATA_SPEC_COUPLED=1`, `STRATA_SPEC_GUMBEL=1`, `STRATA_SPEC_MIN_TEMP=0.7` (`coupled_draft.hpp`, `spec_prob.hpp`) | **Test in Wave 1** |
| **Wave 2 (`#2`)** | Sort-free on-device CUDA sampler | **Built-in & default ON** (`src/kernels/cuda/sampler.cu` split-block CUDA sampler) | Already active |
| **Wave 3 (`#3`)** | Quantized `Q8_0` KV cache | **Built-in & already ON** (`KV: int8` in `compose.yaml`) | Already active |
| **Wave 4A/4B (`#4`)** | `BF16` GDN/GDP recurrent state | **N/A / DROP** — `q4_lite` uses zero-snapshot replay commit (no 8× FP32 `ssm_hist`); live BF16 state was dropped in `nemochonk` (0.16% ceiling + drift risk) | Skip / Drop |
| **Wave 5 (`#5`)** | Dynamic verify window `8 → 16` | **DROP** — net-negative on RTX 3090 in `nemochonk` (`-7.7%` coding greedy, `-96 MiB`); main `strata` has its own `window_rule` | Skip / Drop |
| **Wave 6 (`Bonus`)** | Quantized MTP draft head / smaller draft vocab | **Built-in, opt-in** via `STRATA_MTP_2TIER_VOCAB=1` (`mtp_head_rule.hpp`) and `--mtp-q4 head` | **Test in Wave 2** |
| **New (`#8211`)** | Ampere `sm_86` perf defaults | **Built-in, opt-in** via `STRATA_SM86_PERF=1` (`nv8211.hpp`) | **Test in Wave 3** |
| **New (`rtx30_q4`)** | Dedicated RTX 30-series Qwen4 suite | **Built-in, opt-in** via `STRATA_RTX30_Q4_EXACT=1` / `STRATA_RTX30_Q4=1` (`rtx30_q4.hpp`) | **Test in Wave 4** |
| **New (`q4_arch`)** | Phase 1/2 `q4_arch_switch` flags | **Built-in, opt-in** via `STRATA_Q4_ARCH_EXACT=1` / `STRATA_Q4_ARCH=1` (`q4_arch_switch.hpp`) | **Test in Wave 5** |

---

## 4. Sequential Keep-or-Drop Protocol

Every wave runs against the previous **champion** configuration with zero Docker rebuilds (env var / `STRATA_EXTRA_SET` overrides only):
1. Recreate container with only that wave's override on top of the current champion.
2. Wait for `/health` = 200; capture startup VRAM, expert residency, and MTP status.
3. Run `python3 scripts/q4_bench_suite.py --smoke` (must pass 100%).
4. Run `python3 scripts/q4_bench_suite.py --bench --repeats 3 --out ...`.
5. Record explicit **KEEP** or **DROP** decision:
   - **Wave 1 gate:** `>= +5%` on `B2a`/`B2b`/`B3_coding_sampled`, `<= 1%` regression on `B1`/`B3_coding_greedy`, 100% smoke pass.
   - **Wave 2 gate:** measurable VRAM savings or `>= +2%` tok/s, no acceptance drop, 100% smoke pass.
   - **Waves 3–5 gate:** `>= +2%` net tok/s gain across `B1`–`B3`, no regression `> 1%`, 100% smoke pass.

---

## 5. Experiment Log

All runs tested on RTX 3090 (`sm_86`, 24 GiB VRAM), `UD-IQ4_XS` (10,240/10,240 experts resident in VRAM), 64K ctx, INT8 KV, `--batch 2`, vision CPU, `--repeats 3` (`scripts/q4_bench_suite.py`). Every run passed **8/8 smoke checks**.

| Run | Config | VRAM Used (MiB) | `B1_greedy` | `B2a_sampled_07` | `B2b_sampled_10` | `B3_coding_greedy` | `B3_coding_sampled` | Decision |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `wave0-baseline` | stock `0.2.36` (`SM86_PERF` + `RTX30_Q4_EXACT=1` auto-ON) | 22072 | 223.71 | 206.68 | 209.97 | 271.67 | 258.84 | BASELINE |
| `wave1a-spec-prob` | `STRATA_SPEC_PROB=1` (non-exact under `--batch 2`) | 22074 | 225.09 | 206.31 | 215.84 | 272.85 | 260.54 | DROP (`< +5%`, non-exact) |
| `wave1b-coupled-gumbel` | `STRATA_SPEC_COUPLED=1 STRATA_SPEC_GUMBEL=1` | 22074 | 224.26 | 200.71 | 208.22 | 274.16 | 247.45 | DROP (regression) |
| `wave1c-spec-prob-top` | `STRATA_SPEC_PROB=1 STRATA_SPEC_PROB_GATE=top` | 22074 | 223.93 | 213.32 | 212.01 | 272.88 | 254.39 | DROP (`< +5%`, `-1.7%` coding) |
| `wave2a-2tier-vocab` | `STRATA_MTP_2TIER_VOCAB=1` (no `draft_vocab.bin`) | 22072 | 223.38 | 205.79 | 209.71 | 271.92 | 258.36 | NO-OP (needs `draft_vocab.bin`) |
| `wave2b3-mtp-q4-proj-real` | `--mtp-q4 proj` | 22094 | 210.73 | 218.84 | 210.43 | 266.14 | 257.52 | DROP (`-5.8%` `B1`, `+21 MiB`) |
| `wave2b4-dvocab-en` | `--mtp-draft-vocab draft_vocab_en.bin` | 22138 | 236.25 | 249.83 | 229.24 | 303.02 | 290.55 | STRONG (`+5.6%` to `+20.9%`) |
| `wave2b5-dvocab-en-q4head` | `draft_vocab_en.bin` + `--mtp-q4 head` | 22138 | 240.36 | 249.89 | 235.83 | 303.08 | 290.65 | STRONG (`+7.4%` to `+20.9%`) |
| **`wave2b6-dvocab-2tier-q4head`** | **`draft_vocab.bin` + `--mtp-q4 head` + `STRATA_MTP_2TIER_VOCAB=1`** | **22244** | **240.03** | **250.12** | **235.59** | **303.66** | **292.35** | **KEEP (CHAMPION: `+7.3%` to `+21.0%` + CJK)** |
| `wave3-ablate-sm86-off` | ablation: `STRATA_SM86_PERF=0` | 22080 | 189.33 | 192.50 | 191.86 | 229.94 | 225.87 | PROVES default `SM86_PERF` = `+7.4%..+18.2%` |
| `wave4a-ablate-rtx30-exact-off` | ablation: `STRATA_RTX30_Q4_EXACT=0` | 22410 | 215.98 | 199.88 | 202.21 | 264.14 | 249.83 | PROVES default `RTX30_Q4_EXACT=1` = `+2.8%..+3.8%` |
| `wave4b-rtx30-fast` | `STRATA_RTX30_Q4=1` (fast mode) | 22070 | 133.30 | 160.46 | 145.28 | 235.97 | 210.18 | DROP (**`-13.1%` to `-40.4%`**) |
| `wave5a-q4-arch-exact` | `STRATA_Q4_ARCH_EXACT=1` | 22072 | 223.67 | 205.40 | 208.98 | 273.62 | 259.04 | DROP (flat) |
| `wave5b-q4-arch-fast` | `STRATA_Q4_ARCH=1` | 22072 | 223.63 | 205.72 | 208.84 | 271.26 | 257.93 | DROP (flat) |

---

## 6. `GSQ-RCO-Q4_K_S` (ISTA-DASLab 4.5 bpw K-quant) Benchmark

Tested from `STRATA_MODELS_DIR=/mnt/t/qwen4-strata-data/Strata-data` (POSIX `0700` `state`/`config` kept on Linux ext4 `./strata-data`) with `STRATA_PLE_IO=mmap` (31 GiB host RAM limit; `Q8_0` PLE shard is 21.76 GB). All runs fit **10,240/10,240 experts (100%) in RTX 3090 VRAM (`15.78 GiB`)**, used the embedded `Q4_K/Q4_K` `mtp-rt-blk40` (`541 MiB`, saving **385 MiB** vs `UD-IQ4_XS`'s `926 MiB` `mtp-rt`), and passed **8/8 smoke checks**.

| Config | VRAM Used (MiB) | VRAM Free (MiB) | `B1_greedy` | `B2a_sampled_07` | `B2b_sampled_10` | `B3_coding_greedy` | `B3_coding_sampled` |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `UD-IQ4_XS` Wave 0 (baseline, `ple-io=ram`) | 22,072 | 1,598 | 223.71 | 206.68 | 209.97 | 271.67 | 258.84 |
| `UD-IQ4_XS` Champion (`2-tier + mtp-q4=head`, `ple-io=ram`) | 22,244 | 1,398 | 240.03 | **250.12** | **235.59** | **303.66** | **292.35** |
| `GSQ-RCO-Q4_K_S` Wave 0 (baseline, `ple-io=mmap`) | 21,994 | 1,648 | 238.84 | 156.58* | 164.52* | 275.08 | 224.84* |
| **`GSQ-RCO-Q4_K_S` Wave 1 (`2-tier + mtp-q4=head`)** | **21,994** | **1,648** | **251.38** | **167.48*** | **174.15*** | **281.65** | **232.32*** |
| `GSQ-RCO-Q4_K_S` Wave 2 (`draft_vocab_en + mtp-q4=head`) | 21,888 | 1,754 | 251.22 | 166.14* | 172.19* | 280.58 | 231.04* |
| `GSQ-RCO-Q4_K_S` Wave 3 (`PARALLEL=1`, `VISION=off`, 2-tier) | 21,086 | **2,568** | 251.94 | 164.99* | 172.38* | 281.82 | 229.56* |
| `GSQ-RCO-Q4_K_S` Wave 4 (`ple-io=ram`, `mmap-experts`, 40 GB WSL) | 21,994 | 1,648 | 251.60 | 201.60 | 206.68 | 281.47 | 255.41 |
| `GSQ-RCO-Q4_K_S` Wave 5 (`+ kv-resident=0`) | 22,078 | 1,562 | **252.35** | 223.32 | **228.83** | 279.98 | 280.03 |
| `GSQ-RCO-Q4_K_S` Wave 6A (`STRATA_SPEC_DEPTH=4` — no-op in `q4_lite`) | 22,078 | 1,562 | 251.82 | 223.06 | 228.51 | 278.97 | 278.55 |
| `GSQ-RCO-Q4_K_S` Wave 6B (`ADAPT_SM86=1`, `SPEC_COST=1`, `--spec 3`) | 22,078 | 1,562 | 243.98 | 222.11 | 226.46 | 289.94 | 283.49 |
| `GSQ-RCO-Q4_K_S` Wave 6C (`--spec 4`) | 22,092 | 1,558 | 234.11 | **239.76** | 216.06 | 302.38 | 301.93 |
| `GSQ-RCO-Q4_K_S` Wave 6D (`--spec 5`) | 22,112 | 1,538 | 235.38 | 222.30 | 208.44 | 299.50 | 296.54 |
| **`GSQ-RCO-Q4_K_S` Wave 6E (`--spec 4 + ADAPT_SM86 + SPEC_COST`)** | **22,092** | **1,558** | **245.28** | **232.86** | **227.93** | **308.69** | **302.95** |
| `GSQ-RCO-Q4_K_S` Wave 6F (`--spec 5 + ADAPT_SM86 + SPEC_COST`, `P=1`) | **21,474** | **2,176** | 236.13 | 211.44 | 205.48 | **313.80** | 282.53 |

*\*On 31 GiB WSL2, sampled runs hit uncached pages of the 21 GB `Q8_0` PLE file via `mmap` over 9P (`/mnt/t`). With **39 GiB WSL RAM**, `ple-io=ram` + `mmap-experts=on` locks the full `Q8_0` PLE table in RAM (8.7 GiB headroom, < 1 MiB swap). Adding `kv-resident=0` (at 64K ctx) removes KV streaming and re-enables batched attention launches, and `--spec 4 + STRATA_SPEC_ADAPT_SM86=1 + STRATA_SPEC_COST=1` (**Wave 6E**) beats `UD-IQ4_XS` on coding greedy (**308.69 vs 303.66 tok/s**, +5.0 tok/s) and coding sampled (**302.95 vs 292.35 tok/s**, +10.6 tok/s) with a 263.54 tok/s 5-case average (vs 264.35). **Wave 6F** (`--spec 5`, `parallel=1`) hits **313.80 tok/s** median coding greedy (**314.72 peak**, **443.3 tok/s** `stream_sse`).*

---

## 7. Definition of Done

- [x] Upgrade `Dockerfile`, `compose.yaml`, and `.env.example` to Strata `0.2.36` / Control `0.1.87` / `q4_lite 0.1.84` (from `v0.2.34`).
- [x] Build both `unsloth` and `swift` Docker targets cleanly (`cuda13`).
- [x] Run Wave 0 baseline (`--smoke` + `--bench --repeats 3`).
- [x] Run Waves 1–5 sequentially (plus `SM86_PERF=0` and `RTX30_Q4_EXACT=0` ablations) with explicit KEEP/DROP decisions.
- [x] Apply only kept defaults to `compose.yaml`, update `.env.example` and `README.md`.
- [x] Verify final committed compose config passes `--smoke` and stop test containers (`nvidia-smi` clean).
- [x] Commit cleanly on `plan/q4-3090-optimizations` (never commit/push to `main`/`master`).
