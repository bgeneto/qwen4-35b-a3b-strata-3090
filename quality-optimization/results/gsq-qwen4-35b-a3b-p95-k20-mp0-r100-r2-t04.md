## gsq-qwen4-35b-a3b-p95-k20-mp0-r100-r2-t04 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.4 · concurrency 1 · 2026-12-21 17:40:16

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: gsq-wave6e-champion · sampling_argv: top_p=0.95,top_k=20,min_p=0.0,repetition_penalty=1.0

**Score 92.5** (macro avg) · strict pass 86.6% · wall 707.9 s · 93052 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 98.2 | 87.5% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 91.7 | 83.3% | 6 |
| code | 93.3 | 83.3% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 93.3 | 66.7% | 3 |
| text_ops | 33.9 | 16.7% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.46 |
| Time to first answer token, median (s) | 4.14 |
| Response time median (s) | 6.95 |
| Decode tok/s median | 142.7 |
| Decode tok/s (token-weighted) | 144.9 |
| Output tokens per item, median | 859 |
| Output tokens per passed item | 1604 |
| Reasoning tokens total | 70592 |
| Prefill tok/s (long-context items) | 2018.05 |
| TTFT long-context (s) | 15.83 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
