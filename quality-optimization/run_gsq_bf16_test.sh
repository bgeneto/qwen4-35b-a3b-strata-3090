#!/usr/bin/env bash
# Additional test: GSQ-RCO-Q4_K_S best config with STRATA_PLE=bf16, single quickbench run.
set -euo pipefail
ROOT=/opt/docker/qwen4-35b-a3b-3090
UTIL=$ROOT/quality-optimization
cd "$ROOT"

echo "=== GSQ BF16 compose up $(date) ==="
up_ok=0
for attempt in 1 2 3; do
  if docker compose up -d --force-recreate >/dev/null 2>&1; then up_ok=1; break; fi
  echo "compose up failed attempt $attempt; retry"; sleep 3
done
[ "$up_ok" = 1 ] || { echo "COMPOSE UP FAILED"; exit 1; }

echo "waiting for GSQ BF16 server (PLE bf16 ~41GB download/prepare may take several minutes)..."
ok=0
for i in $(seq 1 720); do
  s=$(curl -s -m 2 http://127.0.0.1:8001/health || true)
  if echo "$s" | grep -q '"status": "ok"'; then ok=1; echo "HEALTHY after ~$((i*5))s: $s"; break; fi
  if [ $((i % 12)) -eq 0 ]; then
    echo "[$((i*5))s] state=$(docker inspect -f '{{.State.Status}}' qwen4-35b-a3b-3090-strata-1 2>/dev/null || echo none) last=$(docker logs --tail 1 qwen4-35b-a3b-3090-strata-1 2>&1 | tail -1)"
  fi
  sleep 5
done
if [ "$ok" != 1 ]; then echo "SERVER NOT HEALTHY"; docker compose logs --tail 80 strata || true; exit 1; fi

echo "=== Running GSQ BF16 single quickbench $(date) ==="
cd "$UTIL"
./run_bench.sh gsq "gsq-bf16-qwen4-35b-a3b-p95-k20-mp0-r100-t06" 0.6 \
  --meta variant=unsloth --meta quant=GSQ-RCO-Q4_K_S --meta ple=bf16 \
  --meta preset=qwen4-3090-gsq-q4ks-bf16 --meta strata_version=0.2.37 \
  --meta top_p=0.95 --meta top_k=20 --meta min_p=0.0 --meta repetition_penalty=1.0 \
  --meta context=262144 --meta effort=xhigh --meta runtime=gsq-wave6e-champion \
  --meta drafting=mtp --meta parallel=2
echo "=== GSQ BF16 TEST DONE $(date) ==="
