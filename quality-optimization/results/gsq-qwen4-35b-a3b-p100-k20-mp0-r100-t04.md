## gsq-qwen4-35b-a3b-p100-k20-mp0-r100-t04 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.4 · concurrency 1 · 2026-12-21 19:26:09

Details: variant: unsloth · quant: GSQ-RCO-Q4_K_S · top_p: 1.0 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh

**Score 90.1** (macro avg) · strict pass 85.1% · wall 760.8 s · 84729 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 100.0 | 100.0% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 83.3 | 83.3% | 6 |
| state | 91.7 | 83.3% | 6 |
| code | 93.3 | 83.3% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 83.3 | 83.3% | 6 |
| structured | 93.3 | 66.7% | 3 |
| text_ops | 36.7 | 16.7% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.48 |
| Time to first answer token, median (s) | 5.09 |
| Response time median (s) | 7.74 |
| Decode tok/s median | 93.3 |
| Decode tok/s (token-weighted) | 127.4 |
| Output tokens per item, median | 994 |
| Output tokens per passed item | 1486 |
| Reasoning tokens total | 62376 |
| Prefill tok/s (long-context items) | 1516.45 |
| TTFT long-context (s) | 21.05 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
