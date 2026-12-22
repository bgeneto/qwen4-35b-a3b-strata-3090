## swift-qwen4-35b-a3b-p95-k20-mp0-r100-t08 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.8 · concurrency 1 · 2026-12-21 22:22:31

Details: variant: swift · quant: IQ4_XS · ple_quant: Q8_0 · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: swift-wave5-champion

**Score 90.8** (macro avg) · strict pass 83.6% · wall 1076.5 s · 80785 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 94.0 | 75.0% | 8 |
| math | 83.3 | 83.3% | 6 |
| logic | 83.3 | 83.3% | 6 |
| state | 87.5 | 66.7% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 100.0 | 100.0% | 3 |
| text_ops | 42.1 | 16.7% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.48 |
| Time to first answer token, median (s) | 6.07 |
| Response time median (s) | 11.52 |
| Decode tok/s median | 115.0 |
| Decode tok/s (token-weighted) | 80.1 |
| Output tokens per item, median | 874 |
| Output tokens per passed item | 1443 |
| Reasoning tokens total | 60286 |
| Prefill tok/s (long-context items) | 1927.9 |
| TTFT long-context (s) | 16.54 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
