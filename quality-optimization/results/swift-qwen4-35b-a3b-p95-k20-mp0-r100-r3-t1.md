## swift-qwen4-35b-a3b-p95-k20-mp0-r100-r3-t1 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=1.0 · concurrency 1 · 2026-12-22 00:51:22

Details: variant: swift · quant: IQ4_XS · ple_quant: Q8_0 · strata_version: 0.2.37 · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: swift-wave5-champion · drafting: mtp · parallel: 3

**Score 91.6** (macro avg) · strict pass 83.6% · wall 1183.7 s · 87704 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 95.4 | 75.0% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 66.7 | 50.0% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 93.3 | 66.7% | 3 |
| text_ops | 44.0 | 16.7% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.59 |
| Time to first answer token, median (s) | 7.49 |
| Response time median (s) | 10.57 |
| Decode tok/s median | 82.3 |
| Decode tok/s (token-weighted) | 79.7 |
| Output tokens per item, median | 923 |
| Output tokens per passed item | 1566 |
| Reasoning tokens total | 67128 |
| Prefill tok/s (long-context items) | 1695.3 |
| TTFT long-context (s) | 18.81 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
