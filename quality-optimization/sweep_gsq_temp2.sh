#!/usr/bin/env bash
set -euo pipefail
cd /opt/docker/qwen4-35b-a3b-3090/quality-optimization
META=(--meta variant=unsloth --meta quant=GSQ-RCO-Q4_K_S \
      --meta top_p=0.95 --meta top_k=20 --meta min_p=0.0 --meta repetition_penalty=1.0 \
      --meta context=262144 --meta effort=xhigh --meta runtime=gsq-wave6e-champion)
for spec in "0.0:gsq-qwen4-35b-a3b-p95-k20-mp0-r100-t0" \
            "0.3:gsq-qwen4-35b-a3b-p95-k20-mp0-r100-t03" \
            "0.5:gsq-qwen4-35b-a3b-p95-k20-mp0-r100-t05"; do
  T=${spec%%:*}; NAME=${spec##*:}
  echo "=== Running $NAME (T=$T) $(date) ==="
  ./run_bench.sh gsq "$NAME" "$T" "${META[@]}" || { echo "FAILED $NAME"; exit 1; }
done
echo "=== REFINE TEMP DONE $(date) ==="
