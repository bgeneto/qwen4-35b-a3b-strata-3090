#!/usr/bin/env bash
# Swift parameter sweep on Strata 0.2.37 at T=1.0 (one variable at a time).
# Default reference already measured: swift-...-p95-k20-mp0-r100-t1 = 96.3.
set -euo pipefail
cd /opt/docker/qwen4-35b-a3b-3090/quality-optimization

# top_p variations (baseline 0.95)
./configure_and_run.sh swift "swift-qwen4-35b-a3b-p90-k20-mp0-r100-t1" 1.0 \
  STRATA_TOP_P=0.90 STRATA_TOP_K=20 STRATA_MIN_P=0.0 STRATA_REPETITION_PENALTY=1.0
./configure_and_run.sh swift "swift-qwen4-35b-a3b-p100-k20-mp0-r100-t1" 1.0 \
  STRATA_TOP_P=1.0 STRATA_TOP_K=20 STRATA_MIN_P=0.0 STRATA_REPETITION_PENALTY=1.0

# top_k variations (baseline 20)
./configure_and_run.sh swift "swift-qwen4-35b-a3b-p95-k10-mp0-r100-t1" 1.0 \
  STRATA_TOP_P=0.95 STRATA_TOP_K=10 STRATA_MIN_P=0.0 STRATA_REPETITION_PENALTY=1.0
./configure_and_run.sh swift "swift-qwen4-35b-a3b-p95-k64-mp0-r100-t1" 1.0 \
  STRATA_TOP_P=0.95 STRATA_TOP_K=64 STRATA_MIN_P=0.0 STRATA_REPETITION_PENALTY=1.0

# min_p variation (baseline 0.0)
./configure_and_run.sh swift "swift-qwen4-35b-a3b-p95-k20-mp05-r100-t1" 1.0 \
  STRATA_TOP_P=0.95 STRATA_TOP_K=20 STRATA_MIN_P=0.05 STRATA_REPETITION_PENALTY=1.0

# repetition_penalty variation (baseline 1.0)
./configure_and_run.sh swift "swift-qwen4-35b-a3b-p95-k20-mp0-r105-t1" 1.0 \
  STRATA_TOP_P=0.95 STRATA_TOP_K=20 STRATA_MIN_P=0.0 STRATA_REPETITION_PENALTY=1.05

# restore baseline sampling in .env (container still last; validation restarts)
./set_env_value.py /opt/docker/qwen4-35b-a3b-3090/.env STRATA_TOP_P 0.95
./set_env_value.py /opt/docker/qwen4-35b-a3b-3090/.env STRATA_TOP_K 20
./set_env_value.py /opt/docker/qwen4-35b-a3b-3090/.env STRATA_MIN_P 0.0
./set_env_value.py /opt/docker/qwen4-35b-a3b-3090/.env STRATA_REPETITION_PENALTY 1.0
echo "=== SWIFT PARAM SWEEP v0237 DONE $(date) ==="
