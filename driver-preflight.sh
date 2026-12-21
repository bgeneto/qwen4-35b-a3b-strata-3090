#!/bin/sh
# Refuse to start when the host NVIDIA driver is older than the minimum the
# installed Strata engine declares, then hand over to the real entrypoint.
set -eu

versions=/opt/strata/component-versions.env
min_driver=
if [ -r "$versions" ]; then
    # shellcheck disable=SC1090
    . "$versions"
    min_driver=${MIN_NVIDIA_DRIVER:-}
fi

if [ -z "$min_driver" ]; then
    echo "driver-preflight: no minimum NVIDIA driver recorded; skipping check" >&2
elif ! command -v nvidia-smi >/dev/null 2>&1; then
    echo "driver-preflight: WARNING: nvidia-smi not found; cannot verify driver >= $min_driver" >&2
else
    driver=$(nvidia-smi --query-gpu=driver_version --format=csv,noheader 2>/dev/null | head -n 1 | tr -d '[:space:]') || driver=
    if [ -z "$driver" ]; then
        echo "driver-preflight: WARNING: could not read the NVIDIA driver version; skipping check" >&2
    else
        lowest=$(printf '%s\n%s\n' "$min_driver" "$driver" | sort -V | head -n 1)
        if [ "$lowest" != "$min_driver" ]; then
            echo "driver-preflight: ERROR: NVIDIA driver $driver is older than the $min_driver required by the" >&2
            echo "driver-preflight: Strata ${CUDA_VARIANT:-cuda} engine (Strata ${STRATA_VERSION:-?}). Update the host driver, or set" >&2
            echo "driver-preflight: STRATA_CUDA_VARIANT=cuda12 in .env and rebuild (scripts/update-strata.sh --build)." >&2
            exit 1
        fi
    fi
fi

exec "$@"
