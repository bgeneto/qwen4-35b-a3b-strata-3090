## swift-qwen4-35b-a3b-p95-k20-mp0-r100-t0 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.0 · concurrency 1 · 2026-12-21 21:37:04

Details: variant: swift · quant: IQ4_XS · ple_quant: Q8_0 · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: swift-wave5-champion

**Score 90.0** (macro avg) · strict pass 82.1% · wall 424.7 s · 73474 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 95.4 | 75.0% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 83.3 | 83.3% | 6 |
| state | 100.0 | 100.0% | 6 |
| code | 86.7 | 83.3% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 95.8 | 87.5% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 93.3 | 66.7% | 3 |
| text_ops | 25.1 | 0.0% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.35 |
| Time to first answer token, median (s) | 2.84 |
| Response time median (s) | 4.59 |
| Decode tok/s median | 188.1 |
| Decode tok/s (token-weighted) | 196.8 |
| Output tokens per item, median | 866 |
| Output tokens per passed item | 1336 |
| Reasoning tokens total | 53085 |
| Prefill tok/s (long-context items) | 2684.55 |
| TTFT long-context (s) | 11.88 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
