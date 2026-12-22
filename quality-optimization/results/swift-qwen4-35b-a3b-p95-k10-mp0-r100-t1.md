## swift-qwen4-35b-a3b-p95-k10-mp0-r100-t1 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=1.0 · concurrency 1 · 2026-12-22 00:20:42

Details: variant: swift · quant: IQ4_XS · ple_quant: Q8_0 · strata_version: 0.2.37 · top_p: 0.95 · top_k: 10 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh

**Score 94.2** (macro avg) · strict pass 88.1% · wall 943.9 s · 100796 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 95.4 | 75.0% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 83.3 | 66.7% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 100.0 | 100.0% | 3 |
| text_ops | 51.1 | 33.3% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.46 |
| Time to first answer token, median (s) | 5.48 |
| Response time median (s) | 9.74 |
| Decode tok/s median | 118.8 |
| Decode tok/s (token-weighted) | 115.3 |
| Output tokens per item, median | 1012 |
| Output tokens per passed item | 1708 |
| Reasoning tokens total | 78929 |
| Prefill tok/s (long-context items) | 2159.4 |
| TTFT long-context (s) | 14.77 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
