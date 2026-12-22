## gsq-qwen4-35b-a3b-t08 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.8 · concurrency 1 · 2026-12-21 17:07:45

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: gsq-wave6e-champion

**Score 92.6** (macro avg) · strict pass 86.6% · wall 1032.7 s · 94018 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 96.1 | 75.0% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 83.3 | 83.3% | 6 |
| state | 87.5 | 83.3% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 100.0 | 100.0% | 3 |
| text_ops | 43.8 | 16.7% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.59 |
| Time to first answer token, median (s) | 6.51 |
| Response time median (s) | 11.31 |
| Decode tok/s median | 104.4 |
| Decode tok/s (token-weighted) | 99.1 |
| Output tokens per item, median | 1073 |
| Output tokens per passed item | 1621 |
| Reasoning tokens total | 69990 |
| Prefill tok/s (long-context items) | 1646.15 |
| TTFT long-context (s) | 19.42 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
