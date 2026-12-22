#!/usr/bin/env bash
set -euo pipefail
cd /opt/docker/qwen4-35b-a3b-3090/quality-optimization
META=(--meta variant=unsloth --meta quant=GSQ-RCO-Q4_K_S \
      --meta top_p=0.95 --meta top_k=20 --meta min_p=0.0 --meta repetition_penalty=1.0 \
      --meta context=262144 --meta effort=xhigh --meta runtime=gsq-wave6e-champion \
      --meta sampling_argv="top_p=0.95,top_k=20,min_p=0.0,repetition_penalty=1.0")

# First repeat also restarts compose with the baseline sampling values.
./configure_and_run.sh gsq "gsq-qwen4-35b-a3b-p95-k20-mp0-r100-r2-t06" 0.6 \
  STRATA_TOP_P=0.95 STRATA_TOP_K=20 STRATA_MIN_P=0.0 STRATA_REPETITION_PENALTY=1.0
for r in 3 4; do
  NAME="gsq-qwen4-35b-a3b-p95-k20-mp0-r100-r${r}-t06"
  echo "=== Running $NAME $(date) ==="
  ./run_bench.sh gsq "$NAME" 0.6 "${META[@]}"
done
echo "=== T06 FINALIST DONE $(date) ==="
