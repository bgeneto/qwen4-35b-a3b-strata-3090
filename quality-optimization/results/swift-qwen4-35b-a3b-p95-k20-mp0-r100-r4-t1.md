## swift-qwen4-35b-a3b-p95-k20-mp0-r100-r4-t1 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=1.0 · concurrency 1 · 2026-12-22 01:06:13

Details: variant: swift · quant: IQ4_XS · ple_quant: Q8_0 · strata_version: 0.2.37 · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · runtime: swift-wave5-champion · drafting: mtp · parallel: 3

**Score 93.7** (macro avg) · strict pass 88.1% · wall 853.2 s · 86196 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 97.9 | 87.5% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 83.3 | 66.7% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 100.0 | 100.0% | 3 |
| text_ops | 47.7 | 33.3% | 6 |
| vision | 95.8 | 83.3% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.45 |
| Time to first answer token, median (s) | 4.52 |
| Response time median (s) | 8.22 |
| Decode tok/s median | 120.1 |
| Decode tok/s (token-weighted) | 109.8 |
| Output tokens per item, median | 995 |
| Output tokens per passed item | 1461 |
| Reasoning tokens total | 66576 |
| Prefill tok/s (long-context items) | 1882.3 |
| TTFT long-context (s) | 16.95 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
