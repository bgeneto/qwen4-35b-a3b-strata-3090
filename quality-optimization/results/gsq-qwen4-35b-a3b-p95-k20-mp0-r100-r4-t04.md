## gsq-qwen4-35b-a3b-p95-k20-mp0-r100-r4-t04 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.4 · concurrency 1 · 2026-12-21 18:13:57

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: gsq-wave6e-champion · sampling_argv: top_p=0.95,top_k=20,min_p=0.0,repetition_penalty=1.0

**Score 87.5** (macro avg) · strict pass 80.6% · wall 873.8 s · 86012 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 93.9 | 75.0% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 58.3 | 50.0% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 83.3 | 83.3% | 6 |
| structured | 93.3 | 66.7% | 3 |
| text_ops | 21.3 | 0.0% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.55 |
| Time to first answer token, median (s) | 5.74 |
| Response time median (s) | 8.72 |
| Decode tok/s median | 112.5 |
| Decode tok/s (token-weighted) | 108.4 |
| Output tokens per item, median | 899 |
| Output tokens per passed item | 1593 |
| Reasoning tokens total | 63342 |
| Prefill tok/s (long-context items) | 1602.35 |
| TTFT long-context (s) | 19.94 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
