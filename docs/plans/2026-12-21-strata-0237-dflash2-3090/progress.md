# Strata `0.2.37` / `0.1.89` (MTP vs DFlash 2) Benchmark Progress

- **Status:** Complete (all 64K runs + Swift 262K completed; GSQ 262K runs cancelled at user request to avoid WSL paging on 39 GiB dev host)
- **Branch:** `plan/strata-0237-dflash2-3090` (branched from `origin/main` at `ffcc659`)
- **Hardware:** Single RTX 3090 24 GiB (`sm_86`), 39 GiB WSL RAM (`232 MiB` baseline VRAM used)
- **Stack:** Strata `0.2.37` / Control `0.1.89` / `q4_lite` `0.1.89` / `cuda13`
- **Sampling env defaults:** `temp=0.2`, `top_p=0.95`, `top_k=20`, `min_p=0.05`, `rep=1.0`, `pres=0.0`, `freq=0.0`, `reasoning_effort=xhigh`

## What Changed in Strata `0.2.37` / `0.1.89` on RTX 3090 (`sm_86`)

- **31 SM86 speed switches on by default** (up from 19 in `0.1.84`), adding `RTX30_Q4`, `KQP_CUDA_FAST`, `HC_BF16TC`, `K256_CPASYNC`, `PF_GEMM_W8A8`, `PA_I8_TR`, `DQ_FAST`, `Q8_V70`, `MMVQ_IL_86Q`, `ATTN_PF`, `UC_SWZ`, `VHEAD_BITPLANE`, plus `STRATA_KQP_PARALLEL=1`.
- **`STRATA_SLOT_GDN_ELASTIC` + `STRATA_SLOT_KV_ELASTIC` active by default:**
  - At `64K` (`--batch 2`, `kv-resident=0`): 2 slot sessions dropped from `1,436.0 MiB` (`0.1.84`) to **`164.0 MiB`** (**1.27 GiB VRAM saved**).
  - At `262K` (`--batch 2`, `kv-resident=32768`): 2 slim slot sessions took `1,312.0 MiB` (`654.4 MiB` each vs `717.2 MiB` in `0.1.84`), keeping `10,239/10,240` experts (`16.25 GiB`, **100.0% hit rate**) and `730 MiB` engine VRAM free.
- **Upstream `0.1.89` DFlash 2 packer bug (NOT bypassed):**
  - `RadixArk/Qwen4-35B-A3B-Dflash2` (`model.safetensors`, `790,326,352 B` + `config.json`) downloads and passes HF SHA-256.
  - `dflash2_pack.py` outputs the exact expected size (`405,419,008 B`), **but `drafting.QWEN4_PACK_SHA256` (`0396fbc9a0569ec33e3890408491ccb1dc7e5c2fc5e771a58763293beed21d29`) mismatches the actual SHA-256 (`b7db0283da0ac68ee28a338876ca71216af285f958b65a2e5af6d4352d6d0476`)**.
  - Strata deletes the pack and silently falls back to `--mtp --spec 3` (without `mtp-q4=head`).
  - Wait for an upstream Control update to re-benchmark real DFlash 2 on RTX 3090.

## Benchmark Comparison: `0.2.36` vs `0.2.37` (3 repeats, `--include-prod`, all 8/8 smoke)

| Run | Version | Ctx | Drafter | Experts | Eng VRAM free | `nvidia-smi` free | `B1` | `B2a` | `B2b` | `B3_g` | `B3_s` | **Avg5** | `B4_p` (`0.2`) | `B5_p` (`0.2`) | **Avg7** |
| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Swift `wave3c-spec5-adapt` | `0.2.36` | 64K | MTP `--spec 5` + adapt + 2-tier | 10,240 | 1,308 MiB | 1,977 MiB | 263.67 | 252.06 | 240.93 | 330.75 | 320.61 | 281.60 | 258.11 | 327.15 | 284.75 |
| **`v0237-swift-mtp-64k`** | **`0.2.37`** | **64K** | **MTP `--spec 5` + adapt + 2-tier** | **10,240** | **1,144 MiB** | **1,577 MiB** | **264.27** | 241.85 | 239.86 | **347.47** | 313.23 | **281.34** | 246.27 | 315.49 | **281.21** |
| `v0237-swift-dflash2-64k`* | `0.2.37` | 64K | *fallback:* MTP `--spec 3`, no 2-tier | 10,240 | 1,156 MiB | 1,603 MiB | 247.40 | 219.49 | 221.46 | 304.22 | 271.47 | 252.81 | 221.46 | 268.58 | 250.58 |
| Swift `wave5-prod-262k` | `0.2.36` | 262K | MTP `--spec 5` + adapt + 2-tier | 10,240 | 894 MiB | 1,563 MiB | 259.37 | 240.87 | 239.99 | 334.33 | 320.64 | 279.04 | 265.42 | 326.63 | 283.89 |
| `v0237-swift-mtp-262k` | `0.2.37` | 262K | MTP `--spec 5` + adapt + 2-tier | 10,239 | 730 MiB | 1,119 MiB | 238.11 | 221.66 | 213.30 | 313.77 | 287.72 | 254.91 | 229.53 | 283.21 | 255.33 |
| GSQ `wave6e-spec4-adapt` | `0.2.36` | 64K | MTP `--spec 4` + adapt + 2-tier | 10,240 | 1,558 MiB | — | 245.28 | 232.86 | 227.93 | 308.69 | 302.95 | 263.54 | — | — | — |
| **`v0237-gsq-mtp-64k`** | **`0.2.37`** | **64K** | **MTP `--spec 4` + adapt + 2-tier** | **10,240** | **1,394 MiB** | **1,833 MiB** | **259.17** | 220.49 | 219.69 | **332.29** | 299.99 | **266.33** | 227.66 | 305.23 | **266.36** |
| `v0237-gsq-dflash2-64k`* | `0.2.37` | 64K | *fallback:* MTP `--spec 3`, no 2-tier | 10,240 | 1,398 MiB | 1,843 MiB | 251.05 | 215.99 | 212.20 | 300.82 | 264.42 | 248.90 | 215.04 | 267.54 | 246.72 |

*\*Both `dflash2` runs hit the upstream `0.1.89` `QWEN4_PACK_SHA256` mismatch and actually executed plain MTP `--spec 3` without `mtp-q4=head`.*

## Key Takeaways

1. **Huge coding & greedy jump on `64K` (`0.2.37` / `0.1.89`):**
   - **Swift `IQ4_XS` + `Q8_0`:** `B3_coding_greedy` jumped **`330.75 → 347.47 tok/s` (+16.7 / +5.1%)**.
   - **`GSQ-RCO-Q4_K_S`:** `B3_coding_greedy` jumped **`308.69 → 332.29 tok/s` (+23.6 / +7.6%)**, `B1_greedy` jumped **`245.28 → 259.17 tok/s` (+13.9 / +5.7%)**, and `Avg5` rose **`263.54 → 266.33`**.
2. **`262K` production note for Swift:** `v0237-swift-mtp-262k` kept `100.0%` hit rate (`10,239/10,240` experts) and passed `8/8` smoke, but scored lower than `0.2.36` (`Avg7 = 255.33` vs `283.89`, `730 MiB` free vs `894 MiB` free, likely influenced by the new `0.1.89` `STRATA_SLOT_KV_ELASTIC` / `kv-resident=32768` behavior on 262K). Worth verifying directly on the 64–128 GB production server before retiring `0.2.36` for 262K Swift.
3. **DFlash 2 blocked by upstream `0.1.89` checksum:** Keep `STRATA_DRAFTING=mtp` until upstream updates `drafting.QWEN4_PACK_SHA256` (`b7db0283...`).
4. **64–128 GB Production `BF16` PLE option:** Set `STRATA_PLE=bf16` with `STRATA_MODEL=GSQ-RCO-Q4_K_S` to download/use the `40.96 GB` full-precision `BF16` PLE table (do not use `ple-io=ram` on 32–40 GB dev hosts).
5. **64-slot concurrency:** Elastic KV (`--kv-grow`), auto `--kv-resident W`, and `STRATA_SLOT_SLIM=1` are ON by default. A full `262K` `int8` KV slot is `~2.64 GiB` (`10,560 B/tok` + `60 MiB` GDN state), so `64 × 262K ≈ 169 GiB` worst-case — keep `STRATA_PARALLEL=2` (or `4`) for maximum single-user speed on a single RTX 3090.

## Ready-to-Paste `v0.2.37` Production `.env` Snippets

### `GSQ-RCO-Q4_K_S` (add `STRATA_PLE=bf16` on 64–128 GB RAM servers)
```dotenv
STRATA_GPU_ID=1
STRATA_PORT=8001
STRATA_BIND=0.0.0.0
STRATA_VISION=on
STRATA_PARALLEL=2
STRATA_CONTEXT=262144
STRATA_MODEL_VARIANT=unsloth
STRATA_MODEL=GSQ-RCO-Q4_K_S
STRATA_PRESET=qwen4-3090-gsq-q4ks
# Optional on 64-128 GB servers: 40.96 GB BF16 PLE table
# STRATA_PLE=bf16
STRATA_VERSION=0.2.37
STRATA_CONTROL_VERSION=0.1.89
STRATA_CONTROL_RELEASE_VERSION=0.2.37
STRATA_Q4_LITE_VERSION=0.1.89
STRATA_Q4_LITE_RELEASE_VERSION=0.2.37
STRATA_CUDA_VARIANT=cuda13
STRATA_DRAFTING=mtp
STRATA_PLE_IO=ram
STRATA_MTP_2TIER_VOCAB=1
STRATA_MTP_SPEC=4
STRATA_SPEC_ADAPT_SM86=1
STRATA_SPEC_COST=1
STRATA_EXTRA_SET="mmap-experts=on"
STRATA_TEMPERATURE=0.2
STRATA_TOP_P=0.95
STRATA_TOP_K=20
STRATA_MIN_P=0.05
STRATA_REPETITION_PENALTY=1.0
STRATA_PRESENCE_PENALTY=0.0
STRATA_FREQUENCY_PENALTY=0.0
STRATA_REASONING_EFFORT=xhigh
STRATA_API_KEY=
```

### Swift `IQ4_XS` + `Q8_0`
```dotenv
STRATA_GPU_ID=1
STRATA_PORT=8001
STRATA_BIND=0.0.0.0
STRATA_VISION=on
STRATA_PARALLEL=2
STRATA_CONTEXT=262144
STRATA_MODEL_VARIANT=swift
STRATA_MODEL_QUANT=IQ4_XS
STRATA_PLE_QUANT=Q8_0
STRATA_VERSION=0.2.37
STRATA_CONTROL_VERSION=0.1.89
STRATA_CONTROL_RELEASE_VERSION=0.2.37
STRATA_Q4_LITE_VERSION=0.1.89
STRATA_Q4_LITE_RELEASE_VERSION=0.2.37
STRATA_CUDA_VARIANT=cuda13
STRATA_DRAFTING=mtp
STRATA_MTP_SOURCE=embedded
STRATA_MTP_EXPERTS=native
STRATA_MTP_2TIER_VOCAB=1
STRATA_MTP_SPEC=5
STRATA_SPEC_ADAPT_SM86=1
STRATA_SPEC_COST=1
STRATA_PLE_IO=ram
STRATA_EXTRA_SET="mmap-experts=on"
STRATA_TEMPERATURE=0.2
STRATA_TOP_P=0.95
STRATA_TOP_K=20
STRATA_MIN_P=0.05
STRATA_REPETITION_PENALTY=1.0
STRATA_PRESENCE_PENALTY=0.0
STRATA_FREQUENCY_PENALTY=0.0
STRATA_REASONING_EFFORT=xhigh
STRATA_API_KEY=
```
