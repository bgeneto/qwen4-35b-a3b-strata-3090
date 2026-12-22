## gsq-qwen4-35b-a3b-p95-k20-mp0-r100-r2-t06 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.6 · concurrency 1 · 2026-12-21 20:43:14

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh

**Score 92.0** (macro avg) · strict pass 83.6% · wall 633.0 s · 86335 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 94.3 | 62.5% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 79.2 | 66.7% | 6 |
| code | 93.3 | 83.3% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 100.0 | 100.0% | 3 |
| text_ops | 37.4 | 16.7% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.38 |
| Time to first answer token, median (s) | 3.92 |
| Response time median (s) | 7.01 |
| Decode tok/s median | 147.8 |
| Decode tok/s (token-weighted) | 152.0 |
| Output tokens per item, median | 897 |
| Output tokens per passed item | 1542 |
| Reasoning tokens total | 64163 |
| Prefill tok/s (long-context items) | 2273.55 |
| TTFT long-context (s) | 14.03 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
