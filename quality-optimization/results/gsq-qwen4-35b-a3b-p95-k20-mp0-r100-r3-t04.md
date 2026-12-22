## gsq-qwen4-35b-a3b-p95-k20-mp0-r100-r3-t04 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.4 · concurrency 1 · 2026-12-21 17:58:48

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: gsq-wave6e-champion · sampling_argv: top_p=0.95,top_k=20,min_p=0.0,repetition_penalty=1.0

**Score 92.2** (macro avg) · strict pass 85.1% · wall 1074.8 s · 85342 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 97.9 | 87.5% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 87.5 | 83.3% | 6 |
| code | 93.3 | 83.3% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 93.3 | 66.7% | 3 |
| text_ops | 38.1 | 16.7% | 6 |
| vision | 95.8 | 83.3% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.68 |
| Time to first answer token, median (s) | 7.23 |
| Response time median (s) | 10.24 |
| Decode tok/s median | 85.2 |
| Decode tok/s (token-weighted) | 87.2 |
| Output tokens per item, median | 831 |
| Output tokens per passed item | 1497 |
| Reasoning tokens total | 62185 |
| Prefill tok/s (long-context items) | 1440.0 |
| TTFT long-context (s) | 22.14 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
