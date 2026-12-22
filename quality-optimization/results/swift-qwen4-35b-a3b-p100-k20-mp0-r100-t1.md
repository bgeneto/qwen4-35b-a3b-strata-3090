## swift-qwen4-35b-a3b-p100-k20-mp0-r100-t1 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=1.0 · concurrency 1 · 2026-12-21 23:25:21

Details: variant: swift · quant: IQ4_XS · ple_quant: Q8_0 · strata_version: 0.2.37 · top_p: 1.0 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh

**Score 91.9** (macro avg) · strict pass 88.1% · wall 856.8 s · 93298 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 100.0 | 100.0% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 79.2 | 66.7% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 100.0 | 100.0% | 3 |
| text_ops | 24.1 | 0.0% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.47 |
| Time to first answer token, median (s) | 5.37 |
| Response time median (s) | 8.63 |
| Decode tok/s median | 126.6 |
| Decode tok/s (token-weighted) | 118.7 |
| Output tokens per item, median | 955 |
| Output tokens per passed item | 1581 |
| Reasoning tokens total | 72136 |
| Prefill tok/s (long-context items) | 2091.85 |
| TTFT long-context (s) | 15.24 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
