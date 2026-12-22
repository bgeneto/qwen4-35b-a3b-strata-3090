## gsq-qwen4-35b-a3b-p95-k20-mp05-r100-t04 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.4 · concurrency 1 · 2026-12-21 20:11:22

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · top_p: 0.95 · top_k: 20 · min_p: 0.05 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh

**Score 92.2** (macro avg) · strict pass 86.6% · wall 825.7 s · 88973 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 98.2 | 87.5% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 83.3 | 83.3% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 95.8 | 87.5% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 100.0 | 100.0% | 3 |
| text_ops | 29.6 | 0.0% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.46 |
| Time to first answer token, median (s) | 5.78 |
| Response time median (s) | 7.6 |
| Decode tok/s median | 122.7 |
| Decode tok/s (token-weighted) | 120.0 |
| Output tokens per item, median | 930 |
| Output tokens per passed item | 1534 |
| Reasoning tokens total | 66473 |
| Prefill tok/s (long-context items) | 1718.85 |
| TTFT long-context (s) | 18.55 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
