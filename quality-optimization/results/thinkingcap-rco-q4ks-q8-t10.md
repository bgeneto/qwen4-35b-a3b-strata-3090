## thinkingcap-rco-q4ks-q8-t10 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=1.0 · concurrency 1 · 2026-12-23 18:23:58

Details: variant: thinkingcap · quant: RCO-Q4_K_S · ple_quant: Q8_0 · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · mtp_spec: 4 · mtp_experts: native

**Score 95.3 ± 7.1** (macro avg) · strict pass 89.6% · wall 522.7 s · 87547 output tokens

| Category | Score | Pass | n |
|---|---|---|---|
| instruction | 95.0 | 87.5% | 8 |
| math | 100.0 | 100.0% | 6 |
| logic | 100.0 | 100.0% | 6 |
| state | 95.8 | 83.3% | 6 |
| code | 96.0 | 83.3% | 6 |
| extraction | 100.0 | 100.0% | 4 |
| tools | 100.0 | 100.0% | 8 |
| science | 100.0 | 100.0% | 6 |
| structured | 100.0 | 100.0% | 3 |
| text_ops | 56.3 | 33.3% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.64 |
| Time to first answer token, median (s) | 3.78 |
| Response time median (s) | 5.99 |
| Decode tok/s median | 196.3 |
| Decode tok/s (token-weighted) | 190.6 |
| Output tokens per item, median | 934 |
| Output tokens per passed item | 1459 |
| Reasoning tokens total | 65667 |
| Prefill tok/s (long-context items) | 4365.55 |
| TTFT long-context (s) | 7.31 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
