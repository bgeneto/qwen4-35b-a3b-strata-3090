## gsq-qwen4-35b-a3b-p95-k64-mp0-r100-t04 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.4 · concurrency 1 · 2026-12-21 19:56:06

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · top_p: 0.95 · top_k: 64 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh

**Score 91.4** (macro avg) · strict pass 83.6% · wall 675.3 s · 88921 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 95.8 | 87.5% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 83.3 | 66.7% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 95.8 | 87.5% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 93.3 | 66.7% | 3 |
| text_ops | 28.6 | 0.0% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.42 |
| Time to first answer token, median (s) | 4.66 |
| Response time median (s) | 6.86 |
| Decode tok/s median | 142.8 |
| Decode tok/s (token-weighted) | 146.8 |
| Output tokens per item, median | 870 |
| Output tokens per passed item | 1588 |
| Reasoning tokens total | 66651 |
| Prefill tok/s (long-context items) | 2276.25 |
| TTFT long-context (s) | 14.02 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
