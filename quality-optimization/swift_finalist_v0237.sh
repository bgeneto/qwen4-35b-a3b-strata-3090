#!/usr/bin/env bash
# Swift finalist validation: 4 identical rounds at T=1.0, default sampling, Strata 0.2.37.
# Round 1 already exists: swift-qwen4-35b-a3b-p95-k20-mp0-r100-t1 = 96.3.
set -euo pipefail
cd /opt/docker/qwen4-35b-a3b-3090/quality-optimization

# Persist final temperature choice in .env and restart with baseline sampling for round 2.
python3 ./set_env_value.py /opt/docker/qwen4-35b-a3b-3090/.env STRATA_TEMPERATURE 1.0 >/dev/null
./configure_and_run.sh swift "swift-qwen4-35b-a3b-p95-k20-mp0-r100-r2-t1" 1.0 \
  STRATA_TOP_P=0.95 STRATA_TOP_K=20 STRATA_MIN_P=0.0 STRATA_REPETITION_PENALTY=1.0

META=(--meta variant=swift --meta quant=IQ4_XS --meta ple_quant=Q8_0 --meta strata_version=0.2.37
      --meta top_p=0.95 --meta top_k=20 --meta min_p=0.0 --meta repetition_penalty=1.0
      --meta context=262144 --meta effort=xhigh --meta runtime=swift-wave5-champion
      --meta drafting=mtp --meta parallel=3)
for r in 3 4; do
  NAME="swift-qwen4-35b-a3b-p95-k20-mp0-r100-r${r}-t1"
  echo "=== Running $NAME $(date) ==="
  ./run_bench.sh swift "$NAME" 1.0 "${META[@]}"
done
echo "=== SWIFT FINALIST VALIDATION DONE $(date) ==="
