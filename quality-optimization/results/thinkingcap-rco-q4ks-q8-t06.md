## thinkingcap-rco-q4ks-q8-t06 — qwen4-35b-a3b
profile `quick` · seed 2027 · effort `xhigh` · T=0.6 · concurrency 1 · 2026-12-23 18:30:21

Details: variant: thinkingcap · quant: RCO-Q4_K_S · ple_quant: Q8_0 · top_p: 0.95 · top_k: 20 · min_p: 0.0 · repetition_penalty: 1.0 · context: 262144 · effort: xhigh · mtp_spec: 4 · mtp_experts: native

**Score 93.2 ± 7.6** (macro avg) · strict pass 88.1% · wall 309.6 s · 73203 output tokens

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
| text_ops | 36.7 | 16.7% | 6 |
| vision | 100.0 | 100.0% | 6 |
| long_context | 100.0 | 100.0% | 2 |

| Metric | Value |
|---|---|
| TTFT median (s) | 0.37 |
| Time to first answer token, median (s) | 2.08 |
| Response time median (s) | 3.1 |
| Decode tok/s median | 331.4 |
| Decode tok/s (token-weighted) | 303.7 |
| Output tokens per item, median | 816 |
| Output tokens per passed item | 1241 |
| Reasoning tokens total | 52444 |
| Prefill tok/s (long-context items) | 3029.7 |
| TTFT long-context (s) | 16.14 |
| Truncated (hit max_tokens) | 0 |
| Errors | 0 |
