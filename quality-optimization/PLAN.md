# Quality optimization plan — Qwen4-35B-A3B (Swift IQ4_XS vs ISTA-DASLab GSQ-RCO-Q4_K_S)

Goal: maximize macro-avg quality score (quickbench `quick`, seed 2027, `reasoning_effort=xhigh`)
on a single RTX 3090, measured as the mean of 4 identical rounds per model.

## Fixed constraints
- Only the two allowed model variants/quantizations.
- Always `reasoning_effort=xhigh`.
- Temperature passed via CLI; temperature tag always in run name (`t02`, `t04`, `t06`, ...).
- Other sampling defaults come from `.env` (requires `docker compose up -d --force-recreate`):
  `STRATA_TOP_P`, `STRATA_TOP_K`, `STRATA_MIN_P`, `STRATA_REPETITION_PENALTY`.
- Benchmark: `/opt/docker/llm-quickbench/run.sh` with `--model qwen4-35b-a3b`.
- Current quickbench (commit 1e34d8f) omits `top_p` from requests, so `.env` `STRATA_TOP_P` is active.

## Champion runtime baselines
- ISTA-DASLab GSQ-RCO-Q4_K_S: Wave 6E champion
  (embedded native MTP, 2-tier vocab, `MTP_SPEC=4`, `ADAPT_SM86=1`, `SPEC_COST=1`, `PLE_IO=ram`,
  `EXTRA_SET="mmap-experts=on"`, 262K ctx, no `kv-resident=0`).
- Swift IQ4_XS + Q8_0: Wave 5 production champion
  (embedded native MTP, 2-tier vocab, `MTP_SPEC=5`, `ADAPT_SM86=1`, `SPEC_COST=1`, `PLE_IO=ram`,
  `EXTRA_SET="mmap-experts=on"`, 262K ctx, no `kv-resident=0`).

## Sampling sweep (quality only)
1. Baselines at T=0.6 for both models (champion runtime, top_p=0.95, top_k=20, min_p=0.0, rep=1.0).
2. Temperature sweep on GSQ: 0.2, 0.4, 0.6, 0.8, 1.0 (one quick run each; maybe 0.0 if needed).
3. Tune top_p / top_k / min_p / repetition_penalty around the best temperature (one variable at a time).
4. Validate best candidate on Swift (temperature sweep / transfer best sampling settings).
5. Final 4 identical rounds for the best config of each model; report mean score.

## Artifacts
- Benchmark outputs: `/opt/docker/llm-quickbench/results/`
- Logs/notes: `quality-optimization/logs/`
- Backups: `.env.quality-backup`, `.env.swift-champion` etc.
