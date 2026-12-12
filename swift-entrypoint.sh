#!/bin/sh
set -eu
# Preserve upstream CLI/shell passthrough and its shutdown handling.
case "${1:-run}" in run|serve) ;; *) exec /opt/strata/entrypoint.sh "$@" ;; esac
export MODEL=GSQ-RCO-IQ3_S
export FAMILY=qwen4-35b-a3b
export PRESET=qwen4-3090-swift
export MODEL_PATH=/data/swift/checkpoint
/opt/swift-hf/bin/python /opt/strata/swift-download.py
exec /opt/strata/entrypoint.sh "$@"
