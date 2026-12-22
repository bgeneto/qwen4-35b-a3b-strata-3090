## swift-qwen4-35b-a3b-p95-k20-mp0-r100-r2-t1 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=1.0 · concurrency 1 · 2026-12-22 00:31:01

Details: variant: swift · quant: IQ4_XS · ple_quant: Q8_0 · strata_version: 0.2.37 · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh

**Score 93.4** (macro avg) · strict pass 86.6% · wall 526.1 s · 79792 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 95.4 | 75.0% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 91.7 | 83.3% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 95.8 | 87.5% | 8 |
| science | 83.3 | 83.3% | 6 |
| structured | 93.3 | 66.7% | 3 |
| text_ops | 61.1 | 50.0% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.37 |
| Time to first answer token, median (s) | 3.44 |
| Response time median (s) | 5.84 |
| Decode tok/s median | 174.0 |
| Decode tok/s (token-weighted) | 170.7 |
| Output tokens per item, median | 846 |
| Output tokens per passed item | 1376 |
| Reasoning tokens total | 59388 |
| Prefill tok/s (long-context items) | 2772.2 |
| TTFT long-context (s) | 11.5 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
