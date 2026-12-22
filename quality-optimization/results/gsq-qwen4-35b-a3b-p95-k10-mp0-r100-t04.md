## gsq-qwen4-35b-a3b-p95-k10-mp0-r100-t04 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.4 · concurrency 1 · 2026-12-21 19:43:22

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · top_p: 0.95 · top_k: 10 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh

**Score 90.8** (macro avg) · strict pass 85.1% · wall 942.2 s · 85003 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 95.8 | 87.5% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 70.8 | 66.7% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 95.8 | 87.5% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 93.3 | 66.7% | 3 |
| text_ops | 33.3 | 16.7% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.54 |
| Time to first answer token, median (s) | 5.3 |
| Response time median (s) | 8.37 |
| Decode tok/s median | 113.7 |
| Decode tok/s (token-weighted) | 97.6 |
| Output tokens per item, median | 937 |
| Output tokens per passed item | 1491 |
| Reasoning tokens total | 62793 |
| Prefill tok/s (long-context items) | 2025.9 |
| TTFT long-context (s) | 15.74 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
