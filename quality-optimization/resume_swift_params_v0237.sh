#!/usr/bin/env bash
# Resume Swift parameter sweep on Strata 0.2.37 at T=1.0 after external kill.
# Current container/.env already has TOP_K=64.
set -euo pipefail
cd /opt/docker/qwen4-35b-a3b-3090/quality-optimization

META=(--meta variant=swift --meta quant=IQ4_XS --meta ple_quant=Q8_0 --meta strata_version=0.2.37
      --meta top_p=0.95 --meta top_k=64 --meta min_p=0.0 --meta repetition_penalty=1.0
      --meta context=262144 --meta effort=xhigh --meta runtime=swift-wave5-champion
      --meta drafting=mtp --meta parallel=3)

# 1) top_k=64 already active in the running container (resume there, no restart needed)
echo "=== Running swift k64 $(date) ==="
./run_bench.sh swift "swift-qwen4-35b-a3b-p95-k64-mp0-r100-t1" 1.0 "${META[@]}"

# 2) min_p=0.05
./configure_and_run.sh swift "swift-qwen4-35b-a3b-p95-k20-mp05-r100-t1" 1.0 \
  STRATA_TOP_P=0.95 STRATA_TOP_K=20 STRATA_MIN_P=0.05 STRATA_REPETITION_PENALTY=1.0

# 3) repetition_penalty=1.05
./configure_and_run.sh swift "swift-qwen4-35b-a3b-p95-k20-mp0-r105-t1" 1.0 \
  STRATA_TOP_P=0.95 STRATA_TOP_K=20 STRATA_MIN_P=0.0 STRATA_REPETITION_PENALTY=1.05

# 4) redo top_k=10 (previous result invalid due to external container kill)
./configure_and_run.sh swift "swift-qwen4-35b-a3b-p95-k10-mp0-r100-t1" 1.0 \
  STRATA_TOP_P=0.95 STRATA_TOP_K=10 STRATA_MIN_P=0.0 STRATA_REPETITION_PENALTY=1.0

# restore baseline sampling in .env (container still last; validation restarts)
./set_env_value.py /opt/docker/qwen4-35b-a3b-3090/.env STRATA_TOP_P 0.95
./set_env_value.py /opt/docker/qwen4-35b-a3b-3090/.env STRATA_TOP_K 20
./set_env_value.py /opt/docker/qwen4-35b-a3b-3090/.env STRATA_MIN_P 0.0
./set_env_value.py /opt/docker/qwen4-35b-a3b-3090/.env STRATA_REPETITION_PENALTY 1.0
echo "=== SWIFT PARAM SWEEP RESUME DONE $(date) ==="
