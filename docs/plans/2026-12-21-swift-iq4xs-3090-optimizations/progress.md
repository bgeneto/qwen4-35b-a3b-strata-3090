# Swift-Qwen4-35B-A3B (`IQ4_XS` + `Q8_0` PLE) Benchmark Progress

- **Status:** Complete — all 12 benchmark waves finished and verified (8/8 smoke on every run)
- **Branch:** `plan/swift-q4-3090-optimizations` (branched from `origin/main` at `57c5947`)
- **Storage:** Native WSL ext4 (`./strata-data/swift-profiles/IQ4_XS-Q8_0/`, `61–62 GiB` total)
- **Hardware:** Single RTX 3090 24 GiB (`sm_86`), 39 GiB WSL RAM, `C:\` steady at `13 GiB` free
- **Stack:** Strata `0.2.36` / Control `0.1.87` / `q4_lite` `0.1.84` (release tag `v0.2.34`) / `cuda13`
- **Sampling env defaults:** `temp=0.2`, `top_p=0.95`, `top_k=20`, `min_p=0.05`, `rep=1.0`, `pres=0.0`, `freq=0.0`, `reasoning_effort=xhigh`

## Native WSL ext4 Storage Metrics

- Full first boot (download `~43.2 GB` + `trunk40` + `mtp-rt-blk40-native` pack): **482 s**
- `21.8 GB` `Q8_0` PLE table locked in RAM (`--ple-io ram`): **4.3 s** (~5.1 GB/s, vs ~150 s over WSL2 9P)
- Total ext4 footprint: `61–62 GiB` in `./strata-data/swift-profiles/IQ4_XS-Q8_0/` (reused freed blocks; `C:\` free stayed at `13 GiB`)
- Embedded MTP draft layer VRAM:
  - `native` (`Q5_K/Q5_K`): `637 MiB` (experts `528`, dense `61`)
  - `q4_0` (`Q4_0/Q4_0`): `583 MiB` (experts `432`, dense `61`)
  - `iq4_nl` (`IQ4_NL/IQ4_NL`): `583 MiB` (experts `432`, dense `61`)
- Built-in RTX 3090 defaults active on all runs: `STRATA_SM86_PERF` (19 exact Ampere switches) and auto-enabled `STRATA_RTX30_Q4_EXACT=1` (`mode=exact, batch=2`).

## Full 12-Wave Results (3 repeats each, `--include-prod`, all 8/8 smoke)

| Wave | Ctx | MTP | Config | Experts | Eng VRAM free | `nvidia-smi` free | `B1` | `B2a` | `B2b` | `B3_g` | `B3_s` | **Avg5** | `B4_p` (`t=0.2`) | `B5_p` (`t=0.2`) | **Avg7** |
| --- | ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `swift-wave0-baseline` | 64K | `native` | `--spec 3`, full draft head (`170.3 MiB`), `kv-resident=32768` | 10,240/10,240 | 1,686 MiB | 2,369 MiB | 254.81 | 226.86 | 224.71 | 283.29 | 281.77 | 254.29 | 227.13 | 282.58 | 254.45 |
| `swift-wave1-2tier-q4head` | 64K | `native` | + 2-tier (`40,525`/`106,299`) + `mtp-q4=head` (`116.8 MiB`/step) | 10,240/10,240 | 1,686 MiB | 2,367 MiB | 236.09 | 239.98 | 236.96 | 298.26 | 298.60 | 261.98 | 246.60 | 297.01 | 264.79 |
| `swift-wave2-kv0` | 64K | `native` | + `kv-resident=0` | 10,240/10,240 | 1,316 MiB | 2,001 MiB | 235.83 | 238.99 | 237.17 | 298.69 | 299.40 | 262.02 | 247.03 | 297.38 | 264.93 |
| `swift-wave3a-spec4` | 64K | `native` | + `--spec 4` (fixed) | 10,240/10,240 | 1,316 MiB | 1,991 MiB | 260.50 | 235.25 | 231.55 | 334.10 | 317.66 | 275.81 | 250.57 | 321.15 | 278.68 |
| `swift-wave3b-spec4-adapt` | 64K | `native` | + `--spec 4` + `ADAPT_SM86=1` + `SPEC_COST=1` | 10,240/10,240 | 1,316 MiB | 1,991 MiB | 252.36 | 233.29 | 244.19 | 323.51 | 324.29 | 275.53 | 247.87 | 322.03 | 278.22 |
| **`swift-wave3c-spec5-adapt`** | **64K** | **`native`** | **`--spec 5` + `ADAPT_SM86=1` + `SPEC_COST=1`** | **10,240/10,240** | **1,308 MiB** | **1,977 MiB** | **263.67** | **252.06** | **240.93** | **330.75** | **320.61** | **281.60** | **258.11** | **327.15** | **284.75** |
| `swift-wave3d-spec5` | 64K | `native` | `--spec 5` (fixed, no adapt) | 10,240/10,240 | 1,308 MiB | 1,977 MiB | 231.07 | 233.55 | 222.96 | 315.21 | 322.02 | 264.96 | 245.36 | 312.28 | 268.92 |
| `swift-wave3e-spec6-adapt` | 64K | `native` | `--spec 6` + `ADAPT_SM86=1` + `SPEC_COST=1` | 10,240/10,240 | 1,304 MiB | 1,967 MiB | 264.72 | 245.36 | 236.01 | 327.11 | 324.57 | 279.55 | 253.44 | 323.74 | 282.14 |
| `swift-wave4a-mtp-q40` | 64K | `q4_0` | `--spec 5` + `ADAPT_SM86=1` + `SPEC_COST=1` | 10,240/10,240 | 1,404 MiB | 2,073 MiB | 270.50 | 248.28 | 232.91 | 325.60 | 321.06 | 279.67 | 255.38 | 322.44 | 282.31 |
| `swift-wave4b-mtp-iq4nl` | 64K | `iq4_nl` | `--spec 5` + `ADAPT_SM86=1` + `SPEC_COST=1` | 10,240/10,240 | 1,404 MiB | 2,069 MiB | 270.55 | 256.56 | 231.44 | 328.43 | 308.63 | 279.12 | 246.38 | 325.71 | 281.10 |
| **`swift-wave5-prod-262k`** | **262K** | **`native`** | **`--spec 5` + `ADAPT_SM86=1` + `SPEC_COST=1`, `kv-resident=32768`** | **10,240/10,240** | **894 MiB** | **1,563 MiB** | **259.37** | **240.87** | **239.99** | **334.33** | **320.64** | **279.04** | **265.42** | **326.63** | **283.89** |
| `swift-wave5b-prod-262k-kv0-caution`* | 262K | `q4_0` | `--spec 5` + adapt + **`--kv-resident 0` (misconfig warning)** | **7,618/10,240** | 708 MiB | 1,335 MiB | 156.45 | 176.71 | 167.55 | 181.46 | 212.06 | 178.85 | 168.19 | 214.85 | 182.47 |

*\*`swift-wave5b-prod-262k-kv0-caution.json`: the `q4_0` preset backup was captured during Wave 4A (which had `kv-resident=0`), so Wave 5B inadvertently kept `--kv-resident 0` at `262K`. That dropped the expert cache from `10,240` (`16.25 GiB`) to `7,618` (`12.09 GiB`, 95.0–99.2% hit rate), collapsing `Avg7` by **-35.7%** (`283.89` → `182.47 tok/s`). This provides direct empirical proof to never set `kv-resident=0` at `262K`.*

## Key Findings

1. **Overall Champion (`swift-wave3c-spec5-adapt` at 64K / `swift-wave5-prod-262k` at 262K):**
   - `STRATA_MTP_SOURCE=embedded`, `STRATA_MTP_EXPERTS=native` (`Q5_K/Q5_K`, `637 MiB`), `STRATA_MTP_2TIER_VOCAB=1`, `mtp-draft-vocab=/opt/strata/terminal/data/draft_vocab.bin`, `mtp-q4=head`, `STRATA_MTP_SPEC=5`, `STRATA_SPEC_ADAPT_SM86=1`, `STRATA_SPEC_COST=1`, `STRATA_PLE_IO=ram`, `mmap-experts=on`.
   - At **64K**: `Avg5 = 281.60 tok/s`, `Avg7 = 284.75 tok/s` (**+11.9%** over Swift Wave 0 baseline `254.45`).
   - At **full 262K + `PARALLEL=2` + `VISION=on`** (keeping default `kv-resident=32768`): ALL `10,240/10,240` experts stay resident (`16.25 GiB`), `894 MiB` engine VRAM free (`STRATA_SLOT_SLIM=1` auto-saved `144.1 MiB`), `Avg5 = 279.04`, **`Avg7 = 283.89`**, **`B3_coding_greedy = 334.33 tok/s`** (highest Swift coding score), **`B4_prod_prose_02 = 265.42 tok/s`**, **`B5_prod_coding_02 = 326.63 tok/s`**.
2. **Adaptive spec depth is essential at `--spec 5`:** Fixed `--spec 5` without `STRATA_SPEC_ADAPT_SM86=1` + `STRATA_SPEC_COST=1` (`wave3d`) scored `Avg7 = 268.92` vs `284.75` (**-15.8 tok/s**).
3. **`--spec 6` adaptive is past the sweet spot:** `wave3e` scored `Avg7 = 282.14` vs `284.75` for `--spec 5`.
4. **`q4_0` and `iq4_nl` MTP save VRAM with a slight average trade-off:** Both drop MTP VRAM from `637 MiB` to `583 MiB` (`+96 MiB` more engine VRAM free at 64K: `1,404` vs `1,308 MiB`) and hit `270.5 tok/s` on `B1_greedy`, while trailing `native` by `-2.4` to `-3.7 tok/s` `Avg7`.
5. **Never use `kv-resident=0` at `262K`:** At `64K`, `kv-resident=0` was flat on short prompts (`+0.14 tok/s` `Avg7`, `-370 MiB` VRAM). At `262K`, it evicted `2,622` experts and collapsed throughput by `-35.7%`.

## Side-by-Side Comparison Across Models (RTX 3090, Strata `0.2.36`)

| Model / Champion | Ctx | `B1_greedy` | `B2a_0.7` | `B2b_1.0` | `B3_coding_g` | `B3_coding_s` | **Avg5** | `B4_p` (`0.2`) | `B5_p` (`0.2`) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `UD-IQ4_XS` Champion (`2-tier + mtp-q4=head`) | 64K | 240.03 | 250.12 | 235.59 | 303.66 | 292.35 | 264.35 | — | — |
| `GSQ-RCO-Q4_K_S` Wave 6E (`spec4 + adapt + kv0`) | 64K | 245.28 | 232.86 | 227.93 | 308.69 | 302.95 | 263.54 | — | — |
| **Swift `IQ4_XS` + `Q8_0` (`wave3c-spec5-adapt`)** | **64K** | **263.67** | **252.06** | **240.93** | 330.75 | 320.61 | **281.60** | 258.11 | **327.15** |
| **Swift `IQ4_XS` + `Q8_0` (`wave5-prod-262k`)** | **262K** | 259.37 | 240.87 | 239.99 | **334.33** | **320.64** | **279.04** | **265.42** | 326.63 |

Swift `IQ4_XS` + `Q8_0` leads **both** previous champions across all 5 shared benchmark cases (**+6.5% Avg5** vs `UD-IQ4_XS`, **+6.8% Avg5** vs `GSQ-RCO-Q4_K_S`, and **+25–30 tok/s** faster on coding!).

## Ready-to-Paste Production `.env` (Swift `IQ4_XS` + `Q8_0`, 262K)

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
# Strata versions
STRATA_VERSION=0.2.36
STRATA_CONTROL_VERSION=0.1.87
STRATA_Q4_LITE_VERSION=0.1.84
STRATA_Q4_LITE_RELEASE_VERSION=0.2.34
STRATA_CUDA_VARIANT=cuda13
# Sampling defaults
STRATA_TEMPERATURE=0.2
STRATA_TOP_P=0.95
STRATA_TOP_K=20
STRATA_MIN_P=0.05
STRATA_REPETITION_PENALTY=1.0
STRATA_PRESENCE_PENALTY=0.0
STRATA_FREQUENCY_PENALTY=0.0
STRATA_REASONING_EFFORT=xhigh
# MTP & RTX 3090 champion tuning (do NOT add kv-resident=0 at 262K)
STRATA_MTP_SOURCE=embedded
STRATA_MTP_EXPERTS=native
STRATA_MTP_2TIER_VOCAB=1
STRATA_MTP_SPEC=5
STRATA_SPEC_ADAPT_SM86=1
STRATA_SPEC_COST=1
STRATA_PLE_IO=ram
STRATA_EXTRA_SET="mmap-experts=on"
STRATA_API_KEY=
```
