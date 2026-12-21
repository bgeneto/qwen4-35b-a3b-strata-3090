# Strata `0.2.37` / `0.1.89` (MTP vs DFlash 2) RTX 3090 Optimization Plan

**Date:** 2026-12-21
**Branch:** `plan/strata-0237-dflash2-3090` (branched from `origin/main` at `ffcc659`)
**Hardware:** Single RTX 3090 24 GiB (`sm_86`), 39 GiB WSL RAM
**Stack:** Strata `0.2.37` / Control `0.1.89` / `q4_lite` `0.1.89` / `cuda13`

## Goal

Upgrade from Strata `0.2.36` / `0.1.84` to **`0.2.37` / `0.1.89`**, expose **`STRATA_DRAFTING`** (`mtp | dflash2 | auto | off`) and **`STRATA_PLE`** (`default | bf16 | q4 | q8`), and benchmark **MTP vs DFlash 2** on RTX 3090 for both:

1. **Swift-Qwen4-35B-A3B (`IQ4_XS` + `Q8_0` PLE)** on native WSL ext4 (`./strata-data/swift-profiles/IQ4_XS-Q8_0/`)
2. **ISTA-DASLab `GSQ-RCO-Q4_K_S` (`Q8_0` PLE)** on `/mnt/t/qwen4-strata-data/Strata-data` (`ple-io=ram`, `mmap-experts=on`)

All runs use `PARALLEL=2`, `VISION=on`, `scripts/q4_bench_suite.py --smoke` (8/8 required) and `--bench --repeats 3 --include-prod` (`temp=0.2` production sampling cases included).
