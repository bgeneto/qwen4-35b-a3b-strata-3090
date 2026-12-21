# Progress Report: Strata 0.2.36 Upgrade & RTX 3090 Optimization Benchmarking

- **Branch:** `plan/q4-3090-optimizations` (from `main` `14f0a83`)
- **Status:** `done`
- **Last updated:** 2026-12-20
- **Hardware:** RTX 3090 (`sm_86`, 24 GiB VRAM, driver `621.47`), 31 GiB host RAM, 677 GB free disk

---

## Wave Status Overview

| Wave | Optimization | Env / Flag | Status | Key Measured Evidence |
| --- | --- | --- | --- | --- |
| **0** | Upgrade Strata `0.2.30 → 0.2.36` + baseline harness | stock `0.2.36` / `0.1.87` / `0.1.84` | **DONE (BASELINE)** | `B1=223.71`, `B2a=206.68`, `B2b=209.97`, `B3_g=271.67`, `B3_s=258.84` (8/8 smoke) |
| **1** | Non-greedy speculative sampling (`nemochonk #1`) | `STRATA_SPEC_PROB`, `STRATA_SPEC_COUPLED`, `STRATA_SPEC_GUMBEL` | **DROP** | `1A`: `+2.8%` `B2b` (non-exact under `--batch 2`); `1B`: `-2.9%` `B2a`, `-4.4%` `B3_s`; `1C`: `+3.2%` `B2a`, `-1.7%` `B3_s` (`< +5%` gate) |
| **2A** | 2-tier vocab without `draft_vocab.bin` | `STRATA_MTP_2TIER_VOCAB=1` | **NO-OP** | Needs `draft_vocab.bin` subset |
| **2B-3** | Q4 MTP projections | `--mtp-q4 proj` | **DROP** | `-5.8%` `B1`, `-2.0%` `B3_g`, `+21 MiB` VRAM |
| **2B-4/5** | EN draft vocab ± Q4 head | `draft_vocab_en.bin` + `--mtp-q4 head` | **SUPERSEDED** | `+7.4%` to `+20.9%` vs Wave 0 (EN-only) |
| **2B-6** | **2-tier draft vocab + Q4 head (`nemochonk #6`)** | **`draft_vocab.bin` + `--mtp-q4 head` + `STRATA_MTP_2TIER_VOCAB=1`** | **KEEP (CHAMPION)** | **`B1=240.03` (`+7.3%`), `B2a=250.12` (`+21.0%`), `B2b=235.59` (`+12.2%`), `B3_g=303.66` (`+11.8%`), `B3_s=292.35` (`+12.9%`), keeps CJK, 8/8 smoke** |
| **3** | Ampere `sm_86` perf defaults (`nv8211.hpp`) | `STRATA_SM86_PERF` (ablation `=0`) | **ALREADY ON** | Built-in 19 exact switches yield **`+7.4%` to `+18.2%`** vs `=0` |
| **4A** | Dedicated RTX 30 exact suite (`rtx30_q4.hpp`) | `STRATA_RTX30_Q4_EXACT=1` (ablation `=0`) | **ALREADY ON** | Auto-enabled by Control `0.2.36` on single 20+ GiB `sm_86`; yields **`+2.8%` to `+3.8%`** vs `=0` |
| **4B** | Dedicated RTX 30 fast mode (`rtx30_q4.hpp`) | `STRATA_RTX30_Q4=1` | **DROP** | Severe regression: **`-13.1%` to `-40.4%`** |
| **5** | Phase 1/2 `q4_arch_switch` flags | `STRATA_Q4_ARCH_EXACT=1` / `STRATA_Q4_ARCH=1` | **DROP** | Flat (`±0.5%`) |

---

## Final Wave 0 → Champion Summary

| Metric | Wave 0 Baseline | Final Champion (`2-tier + mtp-q4=head`) | Delta |
| --- | ---: | ---: | ---: |
| `B1_greedy` | 223.71 tok/s | **240.03 tok/s** | **+7.3%** |
| `B2a_sampled_07` | 206.68 tok/s | **250.12 tok/s** | **+21.0%** |
| `B2b_sampled_10` | 209.97 tok/s | **235.59 tok/s** | **+12.2%** |
| `B3_coding_greedy` | 271.67 tok/s | **303.66 tok/s** | **+11.8%** |
| `B3_coding_sampled` | 258.84 tok/s | **292.35 tok/s** | **+12.9%** |
| `stream_sse` | 309.0 tok/s | **347.9 tok/s** | **+12.6%** |
| VRAM used (RTX 3090) | 22,072 MiB (1,598 MiB free) | 22,244 MiB (1,398 MiB free) | +172 MiB (10,240/10,240 experts still resident) |
| MTP draft head read/step | 417 MiB (`Q6_K`, 248,320 tokens) | **44.5 MiB (`Q4_0`, Tier 0 40,525 tokens)** | **-89.3% draft-head bandwidth** |

---

## Key Technical Notes

1. **Host RAM note:** On this 31 GiB dev host, `ple-io=ram` (10.7 GiB) + CPU expert arena (16.25 GiB) fills 30/31 GiB + 2.9 GiB swap. On 64–128 GB target hosts it fits cleanly with zero swapping.
2. **Empty-string env trap:** `qwen4_family.py` checks key presence (`k in have`), so `STRATA_RTX30_Q4_EXACT=""` in `compose.yaml` disables Control's automatic `STRATA_RTX30_Q4_EXACT=1` default. Keep both `STRATA_RTX30_Q4*` keys omitted from `compose.yaml`.
3. **Note on `wave2b1`/`wave2b2`:** Those initial runs put `STRATA_EXTRA_SET` inside the container override rather than host compose interpolation and saved `draft_vocab: en` without `--mtp-draft-vocab`. Re-run properly in `wave2b3`–`wave2b6` after restoring the clean preset backup.
4. **Release tag split:** `strata-q4-lite-0.1.84` is published under `v0.2.34`, while `strata-control-0.1.87` and Docker scripts are under `v0.2.36`.

---

## `GSQ-RCO-Q4_K_S` (ISTA-DASLab 4.5 bpw) Follow-Up

- **Storage:** Moved heavy model files to `STRATA_MODELS_DIR=/mnt/t/qwen4-strata-data/Strata-data` (`T:\`, 62 GB free after prep) while keeping tiny POSIX `0700` `state`/`config` on Linux ext4 (`./strata-data`). Both `C:\` and `G:\` kept clear (`G:\` restored to 68 GB free).
- **Residency:** **10,240/10,240 experts (100%) in VRAM** (`15.78 GiB`), embedded `Q4_K/Q4_K` `mtp-rt-blk40` (`541 MiB`, **-385 MiB** vs `UD-IQ4_XS`'s `926 MiB`), **1,648 MiB free** (`PARALLEL=2`, `VISION=on`) or **2,568 MiB free** (`PARALLEL=1`, `VISION=off`).
- **Results (all 8/8 smoke pass, `ple-io=mmap`):**
  - Wave 0 baseline: `B1=238.84`, `B2a=156.58*`, `B2b=164.52*`, `B3_g=275.08`, `B3_s=224.84*`
  - **Wave 1 (`2-tier + mtp-q4=head`, winner, 0 MiB extra VRAM):** **`B1=251.38` (+5.2%)**, `B2a=167.48*` (+7.0%), `B2b=174.15*` (+5.9%), **`B3_g=281.65` (+2.4%)**, `B3_s=232.32*` (+3.3%)
  - Wave 2 (`draft_vocab_en + mtp-q4=head`): `B1=251.22`, `B2a=166.14*`, `B2b=172.19*`, `B3_g=280.58`, `B3_s=231.04*` (-106 MiB VRAM, drops CJK)
  - Wave 3 (`PARALLEL=1`, `VISION=off`, 2-tier): **`B1=251.94`**, `B2a=164.99*`, `B2b=172.38*`, **`B3_g=281.82`**, `B3_s=229.56*` (**2,568 MiB free VRAM**)
- *\*Sampled runs stalled on uncached `Q8_0` PLE page faults over WSL2 9P (`/mnt/t`). Re-benchmark on 64–128 GB native Linux with `STRATA_PLE_IO=ram` for zero-fault sampled speeds.*
