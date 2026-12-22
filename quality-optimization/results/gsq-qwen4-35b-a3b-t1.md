## gsq-qwen4-35b-a3b-t1 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=1.0 · concurrency 1 · 2026-12-21 17:26:43

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: gsq-wave6e-champion

**Score 91.6** (macro avg) · strict pass 85.1% · wall 1101.0 s · 96219 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 97.9 | 87.5% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 70.8 | 50.0% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 100.0 | 100.0% | 3 |
| text_ops | 30.6 | 0.0% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.59 |
| Time to first answer token, median (s) | 6.05 |
| Response time median (s) | 11.48 |
| Decode tok/s median | 98.4 |
| Decode tok/s (token-weighted) | 95.0 |
| Output tokens per item, median | 1123 |
| Output tokens per passed item | 1688 |
| Reasoning tokens total | 72997 |
| Prefill tok/s (long-context items) | 1513.4 |
| TTFT long-context (s) | 21.07 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
