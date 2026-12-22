#!/usr/bin/env bash
# Swift IQ4_XS + Q8_0 temperature sweep (default sampling values from Swift template).
set -euo pipefail
cd /opt/docker/qwen4-35b-a3b-3090/quality-optimization
META=(--meta variant=swift --meta quant=IQ4_XS --meta ple_quant=Q8_0
      --meta top_p=0.95 --meta top_k=20 --meta min_p=0.0 --meta repetition_penalty=1.0
      --meta context=262144 --meta effort=xhigh --meta runtime=swift-wave5-champion)
for spec in "0.0:swift-qwen4-35b-a3b-p95-k20-mp0-r100-t0" \
            "0.2:swift-qwen4-35b-a3b-p95-k20-mp0-r100-t02" \
            "0.4:swift-qwen4-35b-a3b-p95-k20-mp0-r100-t04" \
            "0.8:swift-qwen4-35b-a3b-p95-k20-mp0-r100-t08" \
            "1.0:swift-qwen4-35b-a3b-p95-k20-mp0-r100-t1"; do
  T=${spec%%:*}; NAME=${spec##*:}
  echo "=== Running $NAME (T=$T) $(date) ==="
  ./run_bench.sh swift "$NAME" "$T" "${META[@]}" || { echo "FAILED $NAME"; exit 1; }
done
echo "=== SWIFT TEMP SWEEP DONE $(date) ==="
