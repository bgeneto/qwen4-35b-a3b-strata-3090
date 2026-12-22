## swift-qwen4-35b-a3b-p95-k64-mp0-r100-t1 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=1.0 · concurrency 1 · 2026-12-21 23:40:19

Details: variant: swift · quant: IQ4_XS · ple_quant: Q8_0 · strata_version: 0.2.37 · top_p: 0.95 · top_k: 64 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: swift-wave5-champion · drafting: mtp · parallel: 3

**Score 91.7** (macro avg) · strict pass 82.1% · wall 491.3 s · 83714 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 95.7 | 75.0% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 70.8 | 50.0% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 95.8 | 75.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 93.3 | 66.7% | 3 |
| text_ops | 45.2 | 16.7% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.34 |
| Time to first answer token, median (s) | 3.42 |
| Response time median (s) | 4.67 |
| Decode tok/s median | 186.0 |
| Decode tok/s (token-weighted) | 193.7 |
| Output tokens per item, median | 1079 |
| Output tokens per passed item | 1522 |
| Reasoning tokens total | 63143 |
| Prefill tok/s (long-context items) | 2789.1 |
| TTFT long-context (s) | 11.43 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
