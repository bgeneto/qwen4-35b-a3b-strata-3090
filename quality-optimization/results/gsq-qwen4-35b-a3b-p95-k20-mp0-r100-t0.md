## gsq-qwen4-35b-a3b-p95-k20-mp0-r100-t0 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.0 · concurrency 1 · 2026-12-21 18:25:09

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: gsq-wave6e-champion

**Score 93.2** (macro avg) · strict pass 88.1% · wall 586.7 s · 88266 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 100.0 | 100.0% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 95.8 | 83.3% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 93.3 | 66.7% | 3 |
| text_ops | 28.7 | 0.0% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.41 |
| Time to first answer token, median (s) | 3.42 |
| Response time median (s) | 6.2 |
| Decode tok/s median | 163.2 |
| Decode tok/s (token-weighted) | 167.4 |
| Output tokens per item, median | 911 |
| Output tokens per passed item | 1496 |
| Reasoning tokens total | 65069 |
| Prefill tok/s (long-context items) | 2325.7 |
| TTFT long-context (s) | 13.71 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
