## gsq-qwen4-35b-a3b-p95-k20-mp0-r100-t03 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.3 · concurrency 1 · 2026-12-21 18:43:33

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: gsq-wave6e-champion

**Score 93.6** (macro avg) · strict pass 89.6% · wall 1067.3 s · 84773 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 100.0 | 100.0% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 87.5 | 83.3% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 93.3 | 66.7% | 3 |
| text_ops | 42.3 | 16.7% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.67 |
| Time to first answer token, median (s) | 6.64 |
| Response time median (s) | 9.73 |
| Decode tok/s median | 86.8 |
| Decode tok/s (token-weighted) | 87.2 |
| Output tokens per item, median | 928 |
| Output tokens per passed item | 1413 |
| Reasoning tokens total | 62024 |
| Prefill tok/s (long-context items) | 1445.8 |
| TTFT long-context (s) | 22.05 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
