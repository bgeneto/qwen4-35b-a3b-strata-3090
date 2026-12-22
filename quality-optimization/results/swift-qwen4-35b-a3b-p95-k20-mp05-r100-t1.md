## swift-qwen4-35b-a3b-p95-k20-mp05-r100-t1 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=1.0 · concurrency 1 · 2026-12-21 23:53:47

Details: variant: swift · quant: IQ4_XS · ple_quant: Q8_0 · strata_version: 0.2.37 · top_p: 0.95 · top_k: 20 · min_p: 0.05 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh

**Score 92.3** (macro avg) · strict pass 86.6% · wall 727.7 s · 84093 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 97.9 | 87.5% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 87.5 | 83.3% | 6 |
| code | 100.0 | 100.0% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 93.3 | 66.7% | 3 |
| text_ops | 28.6 | 0.0% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.43 |
| Time to first answer token, median (s) | 4.68 |
| Response time median (s) | 7.44 |
| Decode tok/s median | 121.4 |
| Decode tok/s (token-weighted) | 128.2 |
| Output tokens per item, median | 838 |
| Output tokens per passed item | 1450 |
| Reasoning tokens total | 63197 |
| Prefill tok/s (long-context items) | 2178.3 |
| TTFT long-context (s) | 14.73 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
