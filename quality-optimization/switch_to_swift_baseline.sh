#!/usr/bin/env bash
# Switch .env from GSQ (unsloth) to Swift IQ4_XS + Q8_0 champion, restart compose,
# wait for first-boot download/preparation/health, then run baseline T=0.6.
set -euo pipefail
ROOT=/opt/docker/qwen4-35b-a3b-3090
UTIL=$ROOT/quality-optimization
TEMP=${1:-0.6}

# Preserve the GSQ .env currently in place.
cp -a "$ROOT/.env" "$UTIL/env.gsq-before-swift"
# Apply Swift champion template.
cp -a "$UTIL/env.swift-template" "$ROOT/.env"
python3 "$UTIL/set_env_value.py" "$ROOT/.env" STRATA_TEMPERATURE "$TEMP" >/dev/null
python3 "$UTIL/set_env_value.py" "$ROOT/.env" STRATA_CONTEXT 262144 >/dev/null
python3 "$UTIL/set_env_value.py" "$ROOT/.env" STRATA_REASONING_EFFORT xhigh >/dev/null
grep -q '^STRATA_MODEL_VARIANT=swift$' "$ROOT/.env"
grep -q '^STRATA_MODEL_QUANT=IQ4_XS$' "$ROOT/.env"
grep -q '^STRATA_PLE_QUANT=Q8_0$' "$ROOT/.env"
grep -q '^STRATA_CONTEXT=262144$' "$ROOT/.env"
grep -q '^STRATA_REASONING_EFFORT=xhigh$' "$ROOT/.env"
echo "=== Swift .env applied $(date) ==="

cd "$ROOT"
docker compose up -d --force-recreate > "$UTIL/logs/swift-boot-compose.log" 2>&1
echo "compose started; waiting for Swift first boot (download ~43GB + prepare + load)..."
ok=0
for i in $(seq 1 720); do   # up to 60 min
  s=$(curl -s -m 2 http://127.0.0.1:8001/health || true)
  if echo "$s" | grep -q '"status": "ok"'; then ok=1; echo "SWIFT HEALTHY after ~$((i*5))s: $s"; break; fi
  if [ $((i % 12)) -eq 0 ]; then
    echo "[$((i*5))s] state=$(docker inspect -f '{{.State.Status}}' qwen4-35b-a3b-3090-strata-1 2>/dev/null || echo none) last_log=$(docker logs --tail 1 qwen4-35b-a3b-3090-strata-1 2>&1 | tail -1)"
  fi
  sleep 5
done
if [ "$ok" != "1" ]; then
  echo "SWIFT NOT HEALTHY after timeout" >&2
  docker compose logs --tail 100 strata >&2 || true
  exit 1
fi

# Baseline Swift champion at T=0.6 (default sampling values from template)
NAME="swift-qwen4-35b-a3b-t06"
META=(--meta variant=swift --meta quant=IQ4_XS --meta ple_quant=Q8_0
      --meta top_p=0.95 --meta top_k=20 --meta min_p=0.0 --meta repetition_penalty=1.0
      --meta context=262144 --meta effort=xhigh --meta runtime=swift-wave5-champion)
echo "=== Running Swift baseline $NAME $(date) ==="
"$UTIL/run_bench.sh" swift "$NAME" 0.6 "${META[@]}"
echo "=== SWIFT BASELINE DONE $(date) ==="
