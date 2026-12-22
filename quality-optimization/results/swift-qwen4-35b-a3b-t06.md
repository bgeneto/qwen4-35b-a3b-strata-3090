## swift-qwen4-35b-a3b-t06 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.6 · concurrency 1 · 2026-12-21 21:29:15

Details: variant: swift · quant: IQ4_XS · ple_quant: Q8_0 · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: swift-wave5-champion

**Score 91.2** (macro avg) · strict pass 83.6% · wall 354.5 s · 80683 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 96.1 | 75.0% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 83.3 | 83.3% | 6 |
| state | 91.7 | 83.3% | 6 |
| code | 93.3 | 83.3% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 100.0 | 100.0% | 3 |
| text_ops | 30.3 | 0.0% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.3 |
| Time to first answer token, median (s) | 2.35 |
| Response time median (s) | 3.55 |
| Decode tok/s median | 248.4 |
| Decode tok/s (token-weighted) | 266.0 |
| Output tokens per item, median | 950 |
| Output tokens per passed item | 1441 |
| Reasoning tokens total | 59797 |
| Prefill tok/s (long-context items) | 3286.05 |
| TTFT long-context (s) | 9.7 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
