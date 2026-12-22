#!/usr/bin/env bash
# Apply sampling env values, restart compose, wait healthy, run one quickbench round.
# Usage: configure_and_run.sh <tag gsq|swift> <run-name> <temperature> [KEY=VALUE ...]
# Only allowed sampling keys: STRATA_TOP_P, STRATA_TOP_K, STRATA_MIN_P, STRATA_REPETITION_PENALTY.
# Guardrails STRATA_CONTEXT=262144 and STRATA_REASONING_EFFORT=xhigh are enforced.
set -euo pipefail
if [ "$#" -lt 3 ]; then
  echo "usage: $0 <gsq|swift> <run-name> <temperature> [KEY=VALUE ...]" >&2
  exit 2
fi
TAG=$1; NAME=$2; TEMP=$3; shift 3
ROOT=/opt/docker/qwen4-35b-a3b-3090
ENV=$ROOT/.env
UTIL=$ROOT/quality-optimization

for kv in "$@"; do
  key=${kv%%=*}; val=${kv#*=}
  case "$key" in
    STRATA_TOP_P|STRATA_TOP_K|STRATA_MIN_P|STRATA_REPETITION_PENALTY) ;;
    *) echo "REFUSED env key: $key" >&2; exit 2 ;;
  esac
  python3 "$UTIL/set_env_value.py" "$ENV" "$key" "$val"
done

# Guardrails: never change context or effort.
python3 "$UTIL/set_env_value.py" "$ENV" STRATA_CONTEXT 262144 >/dev/null
python3 "$UTIL/set_env_value.py" "$ENV" STRATA_REASONING_EFFORT xhigh >/dev/null
grep -q '^STRATA_CONTEXT=262144$' "$ENV"
grep -q '^STRATA_REASONING_EFFORT=xhigh$' "$ENV"

# Read active sampling values for metadata.
getv() { grep -E "^$1=" "$ENV" | tail -1 | cut -d= -f2-; }
TOP_P=$(getv STRATA_TOP_P); TOP_K=$(getv STRATA_TOP_K)
MIN_P=$(getv STRATA_MIN_P); REP=$(getv STRATA_REPETITION_PENALTY)
VER=$(getv STRATA_VERSION); PLEQ=$(getv STRATA_PLE_QUANT)
echo "=== Config $(date): $NAME | T=$TEMP top_p=$TOP_P top_k=$TOP_K min_p=$MIN_P rep=$REP strata=$VER ==="

cd "$ROOT"
up_ok=0
for attempt in 1 2 3; do
  if docker compose up -d --force-recreate >/dev/null; then up_ok=1; break; fi
  echo "compose up failed (attempt $attempt); retrying..."
  sleep 3
done
if [ "$up_ok" != "1" ]; then echo "COMPOSE UP FAILED" >&2; exit 1; fi
ok=0
for i in $(seq 1 120); do
  s=$(curl -s -m 2 http://127.0.0.1:8001/health || true)
  if echo "$s" | grep -q '"status": "ok"'; then ok=1; echo "HEALTHY after ~$((i*3))s"; break; fi
  sleep 3
done
if [ "$ok" != "1" ]; then
  echo "SERVER NOT HEALTHY" >&2
  docker compose logs --tail 40 strata >&2 || true
  exit 1
fi

META=(--meta variant="$([ "$TAG" = swift ] && echo swift || echo unsloth)"
      --meta quant="$([ "$TAG" = swift ] && echo IQ4_XS || echo GSQ-RCO-Q4_K_S)"
      --meta ple_quant="${PLEQ:-}"
      --meta strata_version="${VER:-}"
      --meta top_p="$TOP_P" --meta top_k="$TOP_K" --meta min_p="$MIN_P"
      --meta repetition_penalty="$REP" --meta context=262144 --meta effort=xhigh)
"$UTIL/run_bench.sh" "$TAG" "$NAME" "$TEMP" "${META[@]}"
