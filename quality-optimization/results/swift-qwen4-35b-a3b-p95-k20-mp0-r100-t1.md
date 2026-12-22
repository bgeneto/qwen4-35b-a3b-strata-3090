## swift-qwen4-35b-a3b-p95-k20-mp0-r100-t1 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=1.0 · concurrency 1 · 2026-12-21 22:58:14

Details: variant: swift · quant: IQ4_XS · ple_quant: Q8_0 · strata_version: 0.2.37 · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: swift-wave5-champion · drafting: mtp · parallel: 3

**Score 96.3** (macro avg) · strict pass 92.5% · wall 399.3 s · 88287 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 97.9 | 87.5% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 91.7 | 83.3% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 100.0 | 100.0% | 3 |
| text_ops | 66.0 | 50.0% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.3 |
| Time to first answer token, median (s) | 2.72 |
| Response time median (s) | 4.49 |
| Decode tok/s median | 246.9 |
| Decode tok/s (token-weighted) | 252.6 |
| Output tokens per item, median | 1023 |
| Output tokens per passed item | 1424 |
| Reasoning tokens total | 67161 |
| Prefill tok/s (long-context items) | 3403.25 |
| TTFT long-context (s) | 9.37 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
