#!/usr/bin/env bash
# Wrapper around llm-quickbench run.sh for the quality optimization campaign.
# Usage: ./run_bench.sh <tag> <run-name> <temperature> [extra quickbench args...]
#   tag: gsq | swift
# Copies the produced JSON/MD/HTML into quality-optimization/results/ and keeps a log.
set -euo pipefail

if [ "$#" -lt 3 ]; then
  echo "usage: $0 <tag> <run-name> <temperature> [extra args...]" >&2
  exit 2
fi
TAG=$1; NAME=$2; TEMP=$3; shift 3
ROOT=/opt/docker/qwen4-35b-a3b-3090
QB=/opt/docker/llm-quickbench
KEY="${STRATA_API_KEY:-${QB_KEY:-}}"
if [ -z "$KEY" ] && [ -f "$ROOT/.env" ]; then
  KEY=$(sed -n 's/^STRATA_API_KEY=//p' "$ROOT/.env" | tail -1)
fi
mkdir -p "$ROOT/quality-optimization/logs" "$ROOT/quality-optimization/results"

cd "$QB"
./run.sh --url http://127.0.0.1:8001/v1 --key "$KEY" --model qwen4-35b-a3b \
  --name "$NAME" --reasoning-effort xhigh --temperature "$TEMP" "$@" \
  2>&1 | tee "$ROOT/quality-optimization/logs/${NAME}.log"

for ext in json md html; do
  if [ -f "$QB/results/${NAME}.${ext}" ]; then
    cp -f "$QB/results/${NAME}.${ext}" "$ROOT/quality-optimization/results/${NAME}.${ext}"
  fi
done
