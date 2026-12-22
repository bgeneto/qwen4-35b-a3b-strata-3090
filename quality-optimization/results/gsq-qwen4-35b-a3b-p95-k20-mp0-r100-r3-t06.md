## gsq-qwen4-35b-a3b-p95-k20-mp0-r100-r3-t06 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.6 · concurrency 1 · 2026-12-21 20:54:32

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: gsq-wave6e-champion · sampling_argv: top_p=0.95,top_k=20,min_p=0.0,repetition_penalty=1.0

**Score 95.6** (macro avg) · strict pass 91.0% · wall 641.4 s · 86661 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 95.4 | 75.0% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 100.0 | 100.0% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 100.0 | 100.0% | 3 |
| text_ops | 51.4 | 33.3% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.4 |
| Time to first answer token, median (s) | 4.55 |
| Response time median (s) | 6.87 |
| Decode tok/s median | 150.6 |
| Decode tok/s (token-weighted) | 148.4 |
| Output tokens per item, median | 1012 |
| Output tokens per passed item | 1421 |
| Reasoning tokens total | 64105 |
| Prefill tok/s (long-context items) | 2302.2 |
| TTFT long-context (s) | 13.85 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
