## gsq-qwen4-35b-a3b-p95-k20-mp0-r105-t04 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.4 · concurrency 1 · 2026-12-21 20:30:41

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.05 · context: 262144 · effort: xhigh

**Score 92.6** (macro avg) · strict pass 85.1% · wall 1072.0 s · 87614 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 96.1 | 75.0% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 91.7 | 66.7% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 83.3 | 83.3% | 6 |
| structured | 100.0 | 100.0% | 3 |
| text_ops | 40.5 | 16.7% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.55 |
| Time to first answer token, median (s) | 6.71 |
| Response time median (s) | 10.83 |
| Decode tok/s median | 88.5 |
| Decode tok/s (token-weighted) | 89.1 |
| Output tokens per item, median | 1027 |
| Output tokens per passed item | 1537 |
| Reasoning tokens total | 64951 |
| Prefill tok/s (long-context items) | 1704.2 |
| TTFT long-context (s) | 18.71 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
