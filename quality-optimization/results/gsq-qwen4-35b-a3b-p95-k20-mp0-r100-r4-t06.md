## gsq-qwen4-35b-a3b-p95-k20-mp0-r100-r4-t06 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.6 · concurrency 1 · 2026-12-21 21:10:11

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: gsq-wave6e-champion · sampling_argv: top_p=0.95,top_k=20,min_p=0.0,repetition_penalty=1.0

**Score 91.3** (macro avg) · strict pass 85.1% · wall 903.5 s · 85104 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 97.9 | 87.5% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 75.0 | 66.7% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 93.3 | 66.7% | 3 |
| text_ops | 29.0 | 0.0% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.49 |
| Time to first answer token, median (s) | 6.36 |
| Response time median (s) | 9.41 |
| Decode tok/s median | 102.7 |
| Decode tok/s (token-weighted) | 102.8 |
| Output tokens per item, median | 992 |
| Output tokens per passed item | 1493 |
| Reasoning tokens total | 62648 |
| Prefill tok/s (long-context items) | 1786.7 |
| TTFT long-context (s) | 17.85 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
