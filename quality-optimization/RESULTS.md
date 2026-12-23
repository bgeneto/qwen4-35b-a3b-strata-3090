# Quality Optimization Results — Qwen4-35B-A3B (RTX 3090, 262144 ctx, effort=xhigh)

Benchmark: `/opt/docker/llm-quickbench` (`quick` profile, 67 items, seed 2027, concurrency 1).
All runs use `reasoning_effort=xhigh` and `STRATA_CONTEXT=262144` (never changed).
Model alias passed: `qwen4-35b-a3b`. Client commit `1e34d8f` omits `top_p` from requests,
so `.env` sampling defaults are honored by the server.

## Archived `.env` runtime champions
- **ISTA-DASLab GSQ-RCO-Q4_K_S**: Wave 6E champion — embedded native MTP, 2-tier vocab,
  `MTP_SPEC=4`, `ADAPT_SM86=1`, `SPEC_COST=1`, `PLE_IO=ram`, `EXTRA_SET="mmap-experts=on"`.
- **Swift IQ4_XS + Q8_0**: Wave 5 production champion — embedded native MTP, 2-tier vocab,
  `MTP_SPEC=5`, `ADAPT_SM86=1`, `SPEC_COST=1`, `PLE_IO=ram`, `EXTRA_SET="mmap-experts=on"`.

## GSQ-RCO-Q4_K_S runs

### Temperature sweep (1 run per temperature; top_p=0.95, top_k=20, min_p=0.0, rep=1.0)

| Run | T | Score | Strict % | Wall s | Output tok | instruction | state | structured | text_ops | vision | logic |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `gsq-qwen4-35b-a3b-t02` | 0.2 | 92.6 | 85.1 | 631.8 | 97929 | 93.6 | 79.2 | 100.0 | 38.6 | 100.0 | 100.0 |
| `gsq-qwen4-35b-a3b-t04` | 0.4 | **95.2** | 91.0 | 1043.0 | 85766 | 97.9 | 83.3 | 100.0 | 61.3 | 100.0 | 100.0 |
| `gsq-qwen4-35b-a3b-t06` | 0.6 | 93.0 | 85.1 | 453.5 | 96494 | 95.7 | 91.7 | 93.3 | 40.1 | 95.8 | 100.0 |
| `gsq-qwen4-35b-a3b-t08` | 0.8 | 92.6 | 86.6 | 1032.7 | 94018 | 96.1 | 87.5 | 100.0 | 43.8 | 100.0 | 83.3 |
| `gsq-qwen4-35b-a3b-t1` | 1.0 | 91.6 | 85.1 | 1101.0 | 96219 | 97.9 | 70.8 | 100.0 | 30.6 | 100.0 | 100.0 |
| `gsq-qwen4-35b-a3b-p95-k20-mp0-r100-t0` | 0.0 | 93.2 | 88.1 | 586.7 | 88266 | 100.0 | 95.8 | 93.3 | 28.7 | 100.0 | 100.0 |
| `gsq-qwen4-35b-a3b-p95-k20-mp0-r100-t03` | 0.3 | 93.6 | 89.6 | 1067.3 | 84773 | 100.0 | 87.5 | 93.3 | 42.3 | 100.0 | 100.0 |
| `gsq-qwen4-35b-a3b-p95-k20-mp0-r100-t05` | 0.5 | 93.2 | 85.1 | 935.5 | 86553 | 94.3 | 83.3 | 100.0 | 41.1 | 100.0 | 100.0 |

Categories not shown (math, code, extraction, tools, science, long_context) were 100.0 in almost
all runs. Single-run scores for `T=0.0/0.3/0.5/0.6/0.8` are 92.6–93.6 and within stochastic noise;
`T=1.0` tends lower (91.6). `T=0.4` is the only temperature with a 4-run mean (91.85 ± 3.20),
whose first run (95.2) was an outlier. Per-run noise is substantial because one
`text_ops`/`state`/`structured` item can move the macro score by 1–4 points. Parameter sweeps
therefore use `T=0.4` as the reference point with known 4-run baseline.

### Parameter sweep at `T=0.4` (single run per candidate; reference = 4-run default 91.85 ± 3.20)

| Run | top_p | top_k | min_p | rep | Score | Strict % | Wall s | Output tok | Main category drags |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| `gsq-qwen4-35b-a3b-p90-k20-mp0-r100-t04` | 0.90 | 20 | 0.0 | 1.0 | 91.0 | 83.6 | 615.5 | 86076 | state 58.3 |
| `gsq-qwen4-35b-a3b-p100-k20-mp0-r100-t04` | 1.00 | 20 | 0.0 | 1.0 | 90.1 | 85.1 | 760.8 | 84729 | logic 83.3, science 83.3, code 93.3 |
| `gsq-qwen4-35b-a3b-p95-k10-mp0-r100-t04` | 0.95 | 10 | 0.0 | 1.0 | 90.8 | 85.1 | 942.2 | 85003 | state 70.8, tools 95.8, text_ops 33.3 |
| `gsq-qwen4-35b-a3b-p95-k64-mp0-r100-t04` | 0.95 | 64 | 0.0 | 1.0 | 91.4 | 83.6 | 675.3 | 88921 | state 83.3, tools 95.8, text_ops 28.6 |
| `gsq-qwen4-35b-a3b-p95-k20-mp05-r100-t04` | 0.95 | 20 | 0.05 | 1.0 | 92.2 | 86.6 | 825.7 | 88973 | tools 95.8, text_ops 29.6 |
| `gsq-qwen4-35b-a3b-p95-k20-mp0-r105-t04` | 0.95 | 20 | 0.0 | 1.05 | 92.6 | 85.1 | 1072.0 | 87614 | science 83.3, instruction 96.1 |

No candidate exceeded the default configuration by more than run-to-run noise; all single runs
fall in the baseline 4-run distribution (mean 91.85, range 87.5–95.2). Defaults
`top_p=0.95, top_k=20, min_p=0.0, repetition_penalty=1.0` remain the most consistent
(Qwen thinking-mode recommendation) and are kept.

### Finalist `T=0.6` validation, default sampling (`p95/k20/mp0/r100`)

| Run | Score | Strict % | Wall s | Output tok | Notes |
|---|---:|---:|---:|---:|---|
| `gsq-qwen4-35b-a3b-t06` | 93.0 | 85.1 | 453.5 | 96494 | round 1 (baseline champion name per example) |
| `gsq-qwen4-35b-a3b-p95-k20-mp0-r100-r2-t06` | 92.0 | 83.6 | 633.0 | 86335 | round 2 |
| `gsq-qwen4-35b-a3b-p95-k20-mp0-r100-r3-t06` | 95.6 | 91.0 | 641.4 | 86661 | round 3 |
| `gsq-qwen4-35b-a3b-p95-k20-mp0-r100-r4-t06` | 91.3 | 85.1 | 903.5 | 85104 | round 4 |
| **Mean ± SD (n=4)** | **92.98 ± 1.88** | 86.2 | 657.9 | 88649 | 0 errors / 0 truncations |

Per-category 4-run means at T=0.6: instruction 95.8, math 100, logic 100, state 86.5,
code 98.3, extraction 100, tools 100, science 100, structured 96.7, **text_ops 39.5**,
vision 99.0, long_context 100. `T=0.4` (91.85 ± 3.20) had worse state (80.2) and text_ops
(38.6) means; `T=0.6` is selected as the GSQ finalist (higher 4-run mean, lower SD, and
the configured `.env` default temperature).

### GSQ FINAL RECOMMENDED CONFIGURATION
- Runtime: GSQ-RCO-Q4_K_S Wave 6E champion (`MTP_SOURCE=embedded`, `MTP_EXPERTS=native`,
  `MTP_2TIER_VOCAB=1`, `MTP_SPEC=4`, `SPEC_ADAPT_SM86=1`, `SPEC_COST=1`, `PLE_IO=ram`,
  `EXTRA_SET="mmap-experts=on"`, context 262144, vision on, parallel 2, effort xhigh).
- Sampling: **`STRATA_TEMPERATURE=0.6`, `STRATA_TOP_P=0.95`, `STRATA_TOP_K=20`,
  `STRATA_MIN_P=0.0`, `STRATA_REPETITION_PENALTY=1.0`**.
- Validated mean over 4 identical runs (Strata 0.2.36, 4-run rows below): **92.98 ± 1.88**
  (range 91.3–95.6; mean of 93.0, 92.0, 95.6, 91.3 = 92.975).
- Persisted at `quality-optimization/env.gsq-quality-best` (versions aligned to current
  repo Strata 0.2.37; GSQ was not re-benchmarked after the 0.2.37 upgrade per user request
  "não precisa retestar nada"—only Swift was measured on 0.2.37).

### Additional GSQ PLE BF16 single-run test (Strata 0.2.37)

Command/config: best GSQ config + `STRATA_PLE=bf16`, `STRATA_PRESET=qwen4-3090-gsq-q4ks-bf16`
(persisted at `quality-optimization/env.gsq-bf16-test`, currently applied in `.env`), single
quickbench run at `T=0.6`, `top_p=0.95`, `top_k=20`, `min_p=0.0`, `rep=1.0`, xhigh, ctx 262144.
First boot BF16 PLE (~41 GB) took ~485 s to healthy.

| Run | Version | PLE | T | Score | Strict % | Wall s | Output tok | Decode tok/s (median) | Prefill long tok/s |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `gsq-bf16-qwen4-35b-a3b-p95-k20-mp0-r100-t06` | 0.2.37 | bf16 | 0.6 | **92.2** | 85.1 | 332.2 | 83093 | 294.0 | 3807.4 |

Categories: instruction 96.1, math 100, logic 100, state 75.0, code 93.3, extraction 100,
tools 100, science 100, structured 100, text_ops 41.7, vision 100, long_context 100;
0 errors/truncations. Result is within stochastic noise of the GSQ Q8/default final (4-run
mean 92.98 ± 1.88; single-run range 91.3–95.6); no reproducible quality improvement from
PLE BF16 in a single run, so the recommended GSQ config remains `env.gsq-quality-best`.
(PLE BF16 did show high throughput in this run, but speed is not the optimization objective.)

### Repeated `T=0.4` validation (top_p=0.95, top_k=20, min_p=0.0, rep=1.0)

| Run | Score | Strict % | Wall s | Output tok | Notes |
|---|---:|---:|---:|---:|---|
| `gsq-qwen4-35b-a3b-t04` | 95.2 | 91.0 | 1043.0 | 85766 | round 1 |
| `gsq-qwen4-35b-a3b-p95-k20-mp0-r100-r2-t04` | 92.5 | 86.6 | 707.9 | 93052 | round 2 |
| `gsq-qwen4-35b-a3b-p95-k20-mp0-r100-r3-t04` | 92.2 | 85.1 | 1074.8 | 85342 | round 3 |
| `gsq-qwen4-35b-a3b-p95-k20-mp0-r100-r4-t04` | 87.5 | 80.6 | 873.8 | 86012 | round 4 |
| **Mean ± SD (n=4)** | **91.85 ± 3.20** | 85.8 | 924.9 | 87793 | high stochastic variance |

Per-category 4-run means at T=0.4: instruction 97.0, math 100, logic 100, state 80.2,
code 96.7, extraction 100, tools 100, science 95.8, structured 95.0, **text_ops 38.7**,
vision 99.0, long_context 100. Major variance comes from a handful of hard items
(`text_ops` L3-01/L4-00/L4-01, `state` L4-00/L4-02, `structured` L2-00).

## Swift IQ4_XS + Q8_0 runs

Champion runtime: Swift `IQ4_XS` + `Q8_0` PLE Wave 5 production champion
(`MTP_SOURCE=embedded`, `MTP_EXPERTS=native`, `MTP_2TIER_VOCAB=1`, `MTP_SPEC=5`,
`SPEC_ADAPT_SM86=1`, `SPEC_COST=1`, `PLE_IO=ram`, `EXTRA_SET="mmap-experts=on"`,
context 262144, vision on, parallel 2, effort xhigh).
First boot: download ~43 GB + preparation + load, **735 s**; served model id
`qwen4-35b-a3b-ud-iq4_xs`.

### Temperature sweep (default sampling: top_p=0.95, top_k=20, min_p=0.0, rep=1.0)

> **Runtime note:** `t0`, `t02`, `t04`, `t06`, `t08` were measured on Strata `0.2.36`
> (q4_lite `0.1.84`). After the repo upgrade to Strata `0.2.37` (q4_lite `0.1.89`,
> `PARALLEL=3`, `DRAFTING=mtp`), the user asked to continue without retesting prior
> points; `t1` (interrupted at 66/67 during upgrade) is resumed on `0.2.37`, and the
> parameter sweep + finalist validation run on `0.2.37`.

| Run | Version | T | Score | Strict % | Wall s | Output tok | instruction | logic | state | code | text_ops |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `swift-qwen4-35b-a3b-t06` | 0.2.36 | 0.6 | 91.2 | 83.6 | 354.5 | 80683 | 96.1 | 83.3 | 91.7 | 93.3 | 30.3 |
| `swift-qwen4-35b-a3b-p95-k20-mp0-r100-t0` | 0.2.36 | 0.0 | 90.0 | 82.1 | 424.7 | 73474 | 95.4 | 83.3 | 100.0 | 86.7 | 25.1 |
| `swift-qwen4-35b-a3b-p95-k20-mp0-r100-t02` | 0.2.36 | 0.2 | 93.0 | 89.6 | 808.1 | 73016 | 98.2 | 100.0 | 70.8 | 100.0 | 46.9 |
| `swift-qwen4-35b-a3b-p95-k20-mp0-r100-t04` | 0.2.36 | 0.4 | 92.5 | 86.6 | 733.4 | 80306 | 95.4 | 100.0 | 87.5 | 86.7 | 40.0 |
| `swift-qwen4-35b-a3b-p95-k20-mp0-r100-t08` | 0.2.36 | 0.8 | 90.8 | 83.6 | 1076.5 | 80785 | 94.0 | 83.3 | 87.5 | 100.0 | 42.1 |
| `swift-qwen4-35b-a3b-p95-k20-mp0-r100-t1` | 0.2.37 | 1.0 | **96.3** | 92.5 | 399.3 | 88287 | 97.9 | 100.0 | 91.7 | 100.0 | 66.0 |

Swift temperature note: `T=1.0` is the best single run (96.3, `text_ops` 66.0) on `0.2.37`,
matching the Qwen4 thinking-mode card (`temperature=1.0, top_p=0.95, top_k=20`).
The Swift parameter sweep is therefore run at `T=1.0`; if no variant beats default
sampling beyond noise, `T=1.0` + defaults becomes the Swift finalist (the existing `t1`
run counts as round 1 of its 4-run validation).

### Swift parameter sweep at `T=1.0` (Strata 0.2.37, single run per candidate)

Reference default sampling `p95/k20/mp0/r100`: `t1` = **96.3** (wall 399.3s, strict 92.5%).

| Run | top_p | top_k | min_p | rep | Score | Strict % | Wall s | Output tok | Notes |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| `swift-qwen4-35b-a3b-p90-k20-mp0-r100-t1` | 0.90 | 20 | 0.0 | 1.0 | 93.6 | 86.6 | 591.3 | 86989 | text_ops 44.0, state 83.3 |
| `swift-qwen4-35b-a3b-p100-k20-mp0-r100-t1` | 1.00 | 20 | 0.0 | 1.0 | 91.9 | 88.1 | 856.8 | 93298 | state 79.2, text_ops 24.1 |
| `swift-qwen4-35b-a3b-p95-k10-mp0-r100-t1` | 0.95 | 10 | 0.0 | 1.0 | 94.2 | 88.1 | 943.9 | 100796 | retry valid; text_ops 51.1, state 83.3 |
| `swift-qwen4-35b-a3b-p95-k64-mp0-r100-t1` | 0.95 | 64 | 0.0 | 1.0 | 91.7 | 82.1 | 491.3 | 83714 | state 70.8, extraction 95.8, text_ops 45.2 |
| `swift-qwen4-35b-a3b-p95-k20-mp05-r100-t1` | 0.95 | 20 | 0.05 | 1.0 | 92.3 | 86.6 | 727.7 | 84093 | text_ops 28.6, state 83.3, structured 93.3 |
| `swift-qwen4-35b-a3b-p95-k20-mp0-r105-t1` | 0.95 | 20 | 0.0 | 1.05 | 90.8 | 85.1 | 515.0 | 77301 | text_ops 26.9, code 83.3, instruction 91.7 |

Conclusion: no parameter variant beats the default sampling (`top_p=0.95, top_k=20,
min_p=0.0, repetition_penalty=1.0`) at `T=1.0`; all variants score 90.8–94.2 vs 96.3 default
(single runs; none better). Default sampling is selected for the Swift finalist and matches
the Qwen4 thinking-mode card. `STRATA_TEMPERATURE=1.0` is persisted in `.env`.

### Finalist Swift 4-round validation (Strata 0.2.37, `T=1.0`, default sampling)

| Run | Score | Strict % | Wall s | Output tok | Decode tok/s (median) |
|---|---:|---:|---:|---:|---:|
| `swift-qwen4-35b-a3b-p95-k20-mp0-r100-t1` (round 1) | 96.3 | 92.5 | 399.3 | 88287 | 246.9 |
| `swift-qwen4-35b-a3b-p95-k20-mp0-r100-r2-t1` | 93.4 | 86.6 | 526.1 | 79792 | 174.0 |
| `swift-qwen4-35b-a3b-p95-k20-mp0-r100-r3-t1` | 91.6 | 83.6 | 1183.7 | 87704 | 82.3 |
| `swift-qwen4-35b-a3b-p95-k20-mp0-r100-r4-t1` | 93.7 | 88.1 | 853.2 | 86196 | 120.1 |
| **Mean ± SD (n=4)** | **93.75 ± 1.94** | 87.7 | 740.6 | 85495 | 155.8 |

0 errors / 0 truncations in all runs. Major remaining error categories are `text_ops`
(mean ≈ 54.7, character-level manipulation), `state` (mean ≈ 83.3), and occasional
`structured`/`science`/`tools`/`vision` single-item misses.

### Swift FINAL RECOMMENDED CONFIGURATION
- Runtime: Swift `IQ4_XS` + `Q8_0` PLE Wave 5 champion (`MTP_SOURCE=embedded`,
  `MTP_EXPERTS=native`, `MTP_2TIER_VOCAB=1`, `MTP_SPEC=5`, `SPEC_ADAPT_SM86=1`, `SPEC_COST=1`,
  `PLE_IO=ram`, `EXTRA_SET="mmap-experts=on"`, `DRAFTING=mtp`, context 262144, vision on,
  `PARALLEL=3`, effort xhigh).
- Sampling: **`STRATA_TEMPERATURE=1.0`, `STRATA_TOP_P=0.95`, `STRATA_TOP_K=20`,
  `STRATA_MIN_P=0.0`, `STRATA_REPETITION_PENALTY=1.0`**.
- Validated mean over 4 identical runs (Strata 0.2.37): **93.75 ± 1.94** (range 91.6–96.3).
- Persisted at `quality-optimization/env.swift-quality-best` and active in repo `.env`
  (server currently healthy serving `qwen4-35b-a3b-ud-iq4_xs`, 262144 ctx).

### Cross-model final summary

| Model / Quant | Version | T | top_p | top_k | min_p | rep | 4-run mean ± SD | Strict pass mean |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| **Swift IQ4_XS + PLE Q8_0** | 0.2.37 | 1.0 | 0.95 | 20 | 0.0 | 1.0 | **93.75 ± 1.94** | 87.7% |
| **ISTA-DASLab GSQ-RCO-Q4_K_S** | 0.2.36 | 0.6 | 0.95 | 20 | 0.0 | 1.0 | **92.98 ± 1.88** | 86.2% |

Both winners use the Qwen thinking-mode defaults (`top_p=0.95`, `top_k=20`, `min_p=0.0`,
`repetition_penalty=1.0`); all tested variants of those parameters were worse or within
noise. Validated temperatures: Swift `T=1.0` (best single and 4-run mean on 0.2.37),
GSQ `T=0.6` (higher 4-run mean and lower variance than `T=0.4`: 92.98±1.88 vs 91.85±3.20).
No further reproducible quality improvement was found across the systematic sweeps.

External interruption note: during `k10`, Docker events show an external `network connect host` and `container kill` on `qwen4-35b-a3b-3090-strata-1`; no OOM/Xid. The first `k10` result is discarded and rerun. `configure_and_run.sh` now retries `docker compose up` on transient network errors.

## ThinkingCap-Qwen4-35B-A3B runs

Tested on Strata `0.2.37` (q4_lite `0.1.89`, `cuda13`) on single RTX 3090 (`GPU 0`, 24576 MiB,
39 GiB host RAM), `STRATA_PLE_QUANT=Q8_0`, `STRATA_PLE_IO=ram`, `STRATA_EXTRA_SET="mmap-experts=on"`,
`STRATA_VISION=on` (`mmproj-ThinkingCap-Qwen4-35B-A3B-f16.gguf`), `STRATA_PARALLEL=2`,
`STRATA_CONTEXT=262144`, `STRATA_MTP_SOURCE=embedded`, `STRATA_MTP_EXPERTS=native`,
`STRATA_MTP_2TIER_VOCAB=1`, `STRATA_SPEC_ADAPT_SM86=1`, `STRATA_SPEC_COST=1`, `effort=xhigh`,
sampling defaults `top_p=0.95, top_k=20, min_p=0.0, repetition_penalty=1.0`.

Both repos worked on the first boot with zero fallbacks:
- `RCO-Q4_K_S + Q8_0` (`MTP_SPEC=4`, served as `qwen4-35b-a3b-gsq-rco-q4_k_s`): `f16` mmproj and embedded native MTP loaded cleanly (`85 s` first boot; `24246 MiB` VRAM, ~30% experts streamed from OS page cache via `mmap-experts=on`; `35 GiB / 39 GiB` RAM used).
- `IQ4_XS + Q8_0` (`MTP_SPEC=5`, served as `qwen4-35b-a3b-ud-iq4_xs`): `f16` mmproj and embedded native `Q5_K` `blk.40` MTP loaded cleanly (`150 s` first boot; `22878 MiB` VRAM / `1445 MiB` free; `34 GiB / 39 GiB` RAM used).

### Speed & smoke benchmarks (`scripts/q4_bench_suite.py --smoke --bench`, 262K ctx, vision on)

| Config | Smoke | B1_greedy | B2a_sampled_07 | B2b_sampled_10 | B3_coding_greedy | B3_coding_sampled |
|---|---:|---:|---:|---:|---:|---:|
| **`RCO-Q4_K_S + Q8_0`** (`MTP_SPEC=4`, cold page cache) | **8/8** | 123.00 tok/s (40.1 ms) | 119.32 tok/s (36.7 ms) | 121.54 tok/s (37.4 ms) | 129.39 tok/s (70.9 ms) | 135.52 tok/s (38.3 ms) |
| **`IQ4_XS + Q8_0`** (`MTP_SPEC=5`) | **8/8** | **246.44 tok/s** (35.2 ms) | **208.37 tok/s** (27.6 ms) | **212.34 tok/s** (27.7 ms) | **313.78 tok/s** (32.9 ms) | **283.66 tok/s** (25.4 ms) |

*(Note: during `llm-quickbench` once `RCO-Q4_K_S`'s OS page cache warmed up, `RCO-Q4_K_S` sustained `196.3 tok/s` median decode at `T=1.0` and **`331.4 tok/s`** median decode at `T=0.6`.)*

### Quality & token efficiency (`llm-quickbench`, `quick` profile, 67 items, seed 2027, `xhigh`)

| Run | Quant + PLE | T | Score | Strict % | Wall s | Output tok (vs Swift / GSQ) | Reasoning tok | Decode med tok/s | Prefill long tok/s |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `thinkingcap-rco-q4ks-q8-t10` | `RCO-Q4_K_S + Q8_0` | 1.0 | **95.3** | **89.6%** | 522.7 | 87547 (+2.4% / −1.2%) | 65667 | 196.3 | 4365.6 |
| `thinkingcap-rco-q4ks-q8-t06` | `RCO-Q4_K_S + Q8_0` | 0.6 | **93.2** | **88.1%** | **309.6** | 73203 (**−14.4%** / **−17.4%**) | 52444 | **331.4** | 3029.7 |
| `thinkingcap-iq4xs-q8-t10` | `IQ4_XS + Q8_0` | 1.0 | 88.3 | 80.6% | 315.9 | 74201 (−13.2% / −16.3%) | 53830 | 292.4 | 5081.7 |
| `thinkingcap-iq4xs-q8-t06` | `IQ4_XS + Q8_0` | 0.6 | 92.3 | 86.6% | 354.9 | **71345** (**−16.6%** / **−19.5%**) | **49910** | 250.8 | **5213.1** |
| *Ref: Swift `IQ4_XS + Q8_0` (4-run mean)* | `IQ4_XS + Q8_0` | 1.0 | *93.75 ± 1.94* | *87.7%* | *740.6* | *85495* | — | *155.8* | — |
| *Ref: ISTA-DASLab `GSQ-RCO-Q4_K_S` (4-run mean)* | `GSQ-RCO-Q4_K_S` | 0.6 | *92.98 ± 1.88* | *86.2%* | *657.9* | *88649* | — | — | — |

Per-category scores (0 errors, 0 truncations in all 4 ThinkingCap runs):

| Run | instruction | math | logic | state | code | extraction | tools | science | structured | text_ops | vision | long_context |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `thinkingcap-rco-q4ks-q8-t10` | 95.0 | 100.0 | 100.0 | **95.8** | 96.0 | 100.0 | 100.0 | 100.0 | 100.0 | **56.3** | **100.0** | 100.0 |
| `thinkingcap-rco-q4ks-q8-t06` | **97.9** | 100.0 | 100.0 | 83.3 | **100.0** | 100.0 | 100.0 | 100.0 | 100.0 | 36.7 | **100.0** | 100.0 |
| `thinkingcap-iq4xs-q8-t10` | 93.6 | 100.0 | 66.7 | 75.0 | **100.0** | 100.0 | 100.0 | 100.0 | 100.0 | 24.9 | **100.0** | 100.0 |
| `thinkingcap-iq4xs-q8-t06` | 96.1 | 100.0 | 100.0 | 83.3 | **100.0** | 100.0 | 100.0 | 100.0 | 100.0 | 28.0 | **100.0** | 100.0 |

### ThinkingCap takeaway & active configuration
- **`RCO-Q4_K_S + Q8_0` clearly outperforms `IQ4_XS + Q8_0`** on quality at both temperatures (`95.3` vs `88.3` at `T=1.0`, `93.2` vs `92.3` at `T=0.6`), matching BottleCap AI's own note that `IQ4_XS` is their weakest 4-bit quant.
- Vision (`f16` projector) scored **100.0%** across all 4 runs.
- At `T=0.6`, ThinkingCap delivers substantial token savings (**−14.4% to −19.5%** fewer output tokens vs Swift/GSQ) and much lower wall time (**309.6 s** on `RCO-Q4_K_S`, **331.4 tok/s** median decode once page cache is warm). Note that each ThinkingCap point above is a **single run** (n=1), whereas Swift/GSQ references are 4-run means (±1.9 SD).
- Recommended daily-driver configuration is **`RCO-Q4_K_S + Q8_0` (`MTP_SPEC=4`, `T=0.6`, `xhigh`, `262144` ctx)** — persisted at `quality-optimization/env.thinkingcap-quality-best` and active in `.env` (`93.2` score, `331.4 tok/s` warm decode median, `309.6 s` wall, −14.4% output tokens vs Swift / −17.4% vs GSQ). Switch `STRATA_TEMPERATURE=1.0` for the peak single-run quality option (`95.3` score / `89.6%` strict, `522.7 s` wall).
