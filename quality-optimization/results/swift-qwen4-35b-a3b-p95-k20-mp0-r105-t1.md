## swift-qwen4-35b-a3b-p95-k20-mp0-r105-t1 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=1.0 · concurrency 1 · 2026-12-22 00:03:42

Details: variant: swift · quant: IQ4_XS · ple_quant: Q8_0 · strata_version: 0.2.37 · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.05 · context: 262144 · effort: xhigh

**Score 90.8** (macro avg) · strict pass 85.1% · wall 515.0 s · 77301 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 91.7 | 75.0% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 87.5 | 83.3% | 6 |
| code | 83.3 | 83.3% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 100.0 | 100.0% | 3 |
| text_ops | 26.9 | 0.0% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.38 |
| Time to first answer token, median (s) | 3.95 |
| Response time median (s) | 5.73 |
| Decode tok/s median | 167.7 |
| Decode tok/s (token-weighted) | 170.0 |
| Output tokens per item, median | 814 |
| Output tokens per passed item | 1356 |
| Reasoning tokens total | 56770 |
| Prefill tok/s (long-context items) | 2544.55 |
| TTFT long-context (s) | 12.54 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
