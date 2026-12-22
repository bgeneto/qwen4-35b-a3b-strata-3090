## swift-qwen4-35b-a3b-p95-k20-mp0-r100-t02 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.2 · concurrency 1 · 2026-12-21 21:51:08

Details: variant: swift · quant: IQ4_XS · ple_quant: Q8_0 · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: swift-wave5-champion

**Score 93.0** (macro avg) · strict pass 89.6% · wall 808.1 s · 73016 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 98.2 | 87.5% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 70.8 | 66.7% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 100.0 | 100.0% | 3 |
| text_ops | 46.9 | 33.3% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.56 |
| Time to first answer token, median (s) | 5.21 |
| Response time median (s) | 8.58 |
| Decode tok/s median | 93.9 |
| Decode tok/s (token-weighted) | 100.5 |
| Output tokens per item, median | 951 |
| Output tokens per passed item | 1217 |
| Reasoning tokens total | 52808 |
| Prefill tok/s (long-context items) | 1674.0 |
| TTFT long-context (s) | 19.04 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
