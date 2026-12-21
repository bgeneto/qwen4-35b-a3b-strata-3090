# Swift-Qwen4-35B-A3B (`IQ4_XS` + `Q8_0` PLE) RTX 3090 Optimization Plan

**Date:** 2026-12-21
**Branch:** `plan/swift-q4-3090-optimizations` (branched from `origin/main` at `57c5947`)
**Hardware:** Single RTX 3090 24 GiB (`sm_86`), WSL2 ext4 storage (`./strata-data`), 39 GiB WSL RAM
**Stack:** Strata `0.2.36` / Control `0.1.87` / `q4_lite` `0.1.84` (release tag `v0.2.34`) / `cuda13`

## Goal

Find the best/champion RTX 3090 configuration for **Swift-Qwen4-35B-A3B** with the user's target profile:

```dotenv
STRATA_MODEL_VARIANT=swift
STRATA_MODEL_QUANT=IQ4_XS
STRATA_PLE_QUANT=Q8_0
STRATA_CUDA_VARIANT=cuda13
STRATA_TEMPERATURE=0.2
STRATA_TOP_P=0.95
STRATA_TOP_K=20
STRATA_MIN_P=0.05
STRATA_REPETITION_PENALTY=1.0
STRATA_PRESENCE_PENALTY=0.0
STRATA_FREQUENCY_PENALTY=0.0
STRATA_REASONING_EFFORT=xhigh
```

All Swift weights (`~43.2 GB` download + `~19.5 GB` `trunk40` + packs ≈ `~64 GB`) are stored inside **native WSL ext4** (`./strata-data/swift-profiles/IQ4_XS-Q8_0/`) to avoid the ~130–250 MB/s WSL2 9P read cap from Windows drives.

## Guardrails

- Keep `STRATA_SM86_PERF` and auto-enabled `STRATA_RTX30_Q4_EXACT=1` intact (never pass empty-string `STRATA_RTX30_Q4*`).
- Do **not** commit `.env` or `strata-data/`.
- Do **not** enable `kv-resident=0` at `STRATA_CONTEXT=262144` (262K KV is ~2.56 GiB/slot and would evict experts).
- Stop container and verify `nvidia-smi` shows `0 MiB` used after testing.
- Abort and re-plan if `C:\` free drops below `3 GB` during download/prep.

## Waves

1. **Wave 0 — Baseline (`swift-wave0-baseline.json`)**
   - `STRATA_CONTEXT=65536`, `STRATA_PARALLEL=2`, `STRATA_VISION=on`, `STRATA_MTP_SOURCE=embedded`, `STRATA_MTP_EXPERTS=native`
   - `ple-io=ram mmap-experts=on conversation-cache-mib=16384 conversation-cache-slots=16`, `STRATA_MTP_2TIER_VOCAB=0`
2. **Wave 1 — 2-tier + Q4_0 MTP draft head (`swift-wave1-2tier-q4head.json`)**
   - Add `mtp-draft-vocab=/opt/strata/terminal/data/draft_vocab.bin mtp-q4=head`, `STRATA_MTP_2TIER_VOCAB=1`
3. **Wave 2 — `kv-resident=0` at 64K (`swift-wave2-kv0.json`)**
   - Add `kv-resident=0` on top of Wave 1 (verify `10240/10240` experts stay resident)
4. **Wave 3 — MTP draft depth & SM86 adaptive sweep (on top of best Wave 1–2)**
   - `3A`: `STRATA_MTP_SPEC=4`
   - `3B`: `STRATA_MTP_SPEC=4`, `STRATA_SPEC_ADAPT_SM86=1`, `STRATA_SPEC_COST=1`
   - `3C`: `STRATA_MTP_SPEC=5`, `STRATA_SPEC_ADAPT_SM86=1`, `STRATA_SPEC_COST=1`
5. **Wave 4 — Embedded MTP expert quant sweep (on top of best Wave 3)**
   - `4A`: `STRATA_MTP_EXPERTS=q4_0`
   - `4B`: `STRATA_MTP_EXPERTS=iq4_nl`
6. **Wave 5 — Production 262K check (`swift-wave5-prod-262k.json`)**
   - Winning Swift config at `STRATA_CONTEXT=262144`, `STRATA_PARALLEL=2`, `STRATA_VISION=on` (**without** `kv-resident=0`)

Each wave runs 8/8 smoke checks plus 3-repeat `scripts/q4_bench_suite.py --bench --repeats 3 --include-prod` (standard `B1`/`B2a`/`B2b`/`B3_g`/`B3_s` plus production-sampling `B4_prod_prose_02`/`B5_prod_coding_02` at `temp=0.2, top_p=0.95, top_k=20, min_p=0.05`).
