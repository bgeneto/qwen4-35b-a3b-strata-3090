## gsq-qwen4-35b-a3b-t02 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.2 · concurrency 1 · 2026-12-21 16:31:56

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: gsq-wave6e-champion

**Score 92.6** (macro avg) · strict pass 85.1% · wall 631.8 s · 97929 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 93.6 | 62.5% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 79.2 | 66.7% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 100.0 | 100.0% | 3 |
| text_ops | 38.6 | 16.7% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.43 |
| Time to first answer token, median (s) | 3.71 |
| Response time median (s) | 5.95 |
| Decode tok/s median | 167.0 |
| Decode tok/s (token-weighted) | 171.7 |
| Output tokens per item, median | 960 |
| Output tokens per passed item | 1718 |
| Reasoning tokens total | 75244 |
| Prefill tok/s (long-context items) | 2218.15 |
| TTFT long-context (s) | 14.37 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
