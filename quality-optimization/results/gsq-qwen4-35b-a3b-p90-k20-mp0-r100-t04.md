## gsq-qwen4-35b-a3b-p90-k20-mp0-r100-t04 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.4 · concurrency 1 · 2026-12-21 19:12:01

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · top_p: 0.90 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh

**Score 91.0** (macro avg) · strict pass 83.6% · wall 615.5 s · 86076 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 97.9 | 87.5% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 58.3 | 33.3% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 93.3 | 66.7% | 3 |
| text_ops | 42.5 | 16.7% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.41 |
| Time to first answer token, median (s) | 4.21 |
| Response time median (s) | 6.33 |
| Decode tok/s median | 147.0 |
| Decode tok/s (token-weighted) | 157.1 |
| Output tokens per item, median | 919 |
| Output tokens per passed item | 1537 |
| Reasoning tokens total | 62698 |
| Prefill tok/s (long-context items) | 2237.7 |
| TTFT long-context (s) | 14.25 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
