## gsq-bf16-qwen4-35b-a3b-p95-k20-mp0-r100-t06 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.6 · concurrency 1 · 2026-12-22 01:29:49

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · ple: bf16 · preset: qwen4-3090-gsq-q4ks-bf16 · strata_version: 0.2.37 · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: gsq-wave6e-champion · drafting: mtp · parallel: 2

**Score 92.2** (macro avg) · strict pass 85.1% · wall 332.2 s · 83093 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 96.1 | 75.0% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 75.0 | 66.7% | 6 |
| code | 93.3 | 83.3% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 100.0 | 100.0% | 3 |
| text_ops | 41.7 | 16.7% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.28 |
| Time to first answer token, median (s) | 2.54 |
| Response time median (s) | 3.73 |
| Decode tok/s median | 294.0 |
| Decode tok/s (token-weighted) | 291.5 |
| Output tokens per item, median | 1055 |
| Output tokens per passed item | 1458 |
| Reasoning tokens total | 59974 |
| Prefill tok/s (long-context items) | 3807.4 |
| TTFT long-context (s) | 8.37 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
