## gsq-qwen4-35b-a3b-p95-k20-mp0-r100-t05 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.5 · concurrency 1 · 2026-12-21 18:59:45

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: gsq-wave6e-champion

**Score 93.2** (macro avg) · strict pass 85.1% · wall 935.5 s · 86553 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 94.3 | 62.5% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 83.3 | 66.7% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 100.0 | 100.0% | 3 |
| text_ops | 41.1 | 16.7% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.57 |
| Time to first answer token, median (s) | 5.74 |
| Response time median (s) | 8.62 |
| Decode tok/s median | 103.3 |
| Decode tok/s (token-weighted) | 101.9 |
| Output tokens per item, median | 839 |
| Output tokens per passed item | 1518 |
| Reasoning tokens total | 63513 |
| Prefill tok/s (long-context items) | 1542.65 |
| TTFT long-context (s) | 20.7 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
