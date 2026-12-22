#!/usr/bin/env bash
# GSQ parameter sweep at T=0.4 (one run per candidate, all other values at baseline).
# Each config is applied to .env + docker compose restart by configure_and_run.sh.
set -euo pipefail
cd /opt/docker/qwen4-35b-a3b-3090/quality-optimization

run() {
  local tag="$1" name="$2" temp="$3"; shift 3
  echo "### $(date) $name"
  ./configure_and_run.sh gsq "$name" "$temp" \
    STRATA_TOP_P=0.95 STRATA_TOP_K=20 STRATA_MIN_P=0.0 STRATA_REPETITION_PENALTY=1.0 \
    "$@" || { echo "FAILED $name"; exit 1; }
}

# top_p variations (baseline 0.95)
./configure_and_run.sh gsq "gsq-qwen4-35b-a3b-p90-k20-mp0-r100-t04" 0.4 \
  STRATA_TOP_P=0.90 STRATA_TOP_K=20 STRATA_MIN_P=0.0 STRATA_REPETITION_PENALTY=1.0
./configure_and_run.sh gsq "gsq-qwen4-35b-a3b-p100-k20-mp0-r100-t04" 0.4 \
  STRATA_TOP_P=1.0 STRATA_TOP_K=20 STRATA_MIN_P=0.0 STRATA_REPETITION_PENALTY=1.0

# top_k variations (baseline 20)
./configure_and_run.sh gsq "gsq-qwen4-35b-a3b-p95-k10-mp0-r100-t04" 0.4 \
  STRATA_TOP_P=0.95 STRATA_TOP_K=10 STRATA_MIN_P=0.0 STRATA_REPETITION_PENALTY=1.0
./configure_and_run.sh gsq "gsq-qwen4-35b-a3b-p95-k64-mp0-r100-t04" 0.4 \
  STRATA_TOP_P=0.95 STRATA_TOP_K=64 STRATA_MIN_P=0.0 STRATA_REPETITION_PENALTY=1.0

# min_p variation (baseline 0.0)
./configure_and_run.sh gsq "gsq-qwen4-35b-a3b-p95-k20-mp05-r100-t04" 0.4 \
  STRATA_TOP_P=0.95 STRATA_TOP_K=20 STRATA_MIN_P=0.05 STRATA_REPETITION_PENALTY=1.0

# repetition_penalty variation (baseline 1.0)
./configure_and_run.sh gsq "gsq-qwen4-35b-a3b-p95-k20-mp0-r105-t04" 0.4 \
  STRATA_TOP_P=0.95 STRATA_TOP_K=20 STRATA_MIN_P=0.0 STRATA_REPETITION_PENALTY=1.05

# restore baseline sampling in .env
./set_env_value.py /opt/docker/qwen4-35b-a3b-3090/.env STRATA_TOP_P 0.95
./set_env_value.py /opt/docker/qwen4-35b-a3b-3090/.env STRATA_TOP_K 20
./set_env_value.py /opt/docker/qwen4-35b-a3b-3090/.env STRATA_MIN_P 0.0
./set_env_value.py /opt/docker/qwen4-35b-a3b-3090/.env STRATA_REPETITION_PENALTY 1.0
echo "=== PARAM SWEEP DONE $(date) ==="
