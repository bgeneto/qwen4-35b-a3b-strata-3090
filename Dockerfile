# Component versions are resolved by scripts/update-strata.sh (written to .env and
# passed in by compose.yaml). The defaults below only apply to a bare `docker build`.
ARG CUDA_VARIANT=cuda12
ARG STRATA_VERSION=0.2.37
ARG CONTROL_VERSION=0.1.89
ARG CONTROL_RELEASE_VERSION=0.2.37
ARG Q4_LITE_VERSION=0.1.89
ARG Q4_LITE_RELEASE_VERSION=0.2.37
ARG ENGINE_VERSION=0.1.84
ARG ENGINE_RELEASE_VERSION=0.2.34
ARG MIN_NVIDIA_DRIVER=

FROM ubuntu:24.04 AS release

# Use the official binary packages. The general engine is used by the upstream
# Docker startup check. The q4_lite engine serves the Qwen4 GGUF.
ARG CUDA_VARIANT
ARG STRATA_VERSION
ARG CONTROL_VERSION
ARG CONTROL_RELEASE_VERSION
ARG Q4_LITE_VERSION
ARG Q4_LITE_RELEASE_VERSION
ARG ENGINE_VERSION
ARG ENGINE_RELEASE_VERSION
ARG MIN_NVIDIA_DRIVER
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*

RUN <<'SH'
set -eu
case "$CUDA_VARIANT" in
    cuda12|cuda13) ;;
    *) echo 'CUDA_VARIANT must be cuda12 or cuda13' >&2; exit 2 ;;
esac

release_base=https://github.com/Niko1221/Strata/releases/download
source_base=https://raw.githubusercontent.com/Niko1221/Strata/v$STRATA_VERSION/tools/docker
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"

fetch() {
    curl --fail --silent --show-error --location --retry 4 --connect-timeout 20 "$@"
}

unpack() {
    tag=$1
    asset=$2
    marker=$3
    target=$4
    mkdir unpacked
    fetch "$release_base/$tag/SHA256SUMS.txt" -o checksums
    awk -v file="$asset" '
        $2 == file || $2 == "*" file { print $1 "  " file; found++ }
        END { if (found != 1) exit 1 }
    ' checksums > expected
    fetch "$release_base/$tag/$asset" -o "$asset"
    sha256sum --check expected
    tar -xzf "$asset" -C unpacked
    package=$(find unpacked -maxdepth 3 -name "$marker" -type f -print)
    test -f "$package"
    package=${package%/*}
    if [ "$marker" = strata ]; then package=${package%/*}; fi
    mkdir -p "$(dirname "$target")"
    mv "$package" "$target"
    rm -rf unpacked "$asset" checksums expected
}

unpack "v$CONTROL_RELEASE_VERSION" "strata-control-$CONTROL_VERSION-linux-x86_64.tar.gz" strata /opt/strata/terminal
unpack "v$Q4_LITE_RELEASE_VERSION" "strata-q4-lite-$Q4_LITE_VERSION-linux-x86_64-cuda-$CUDA_VARIANT.tar.gz" engine-component.json \
    "/opt/strata/components/shapes/q4_lite/engine/$Q4_LITE_VERSION-linux-x86_64-cuda-$CUDA_VARIANT"
unpack "v$ENGINE_RELEASE_VERSION" "strata-engine-$ENGINE_VERSION-linux-x86_64-cuda-$CUDA_VARIANT.tar.gz" engine-component.json \
    "/opt/strata/components/engine/$ENGINE_VERSION-linux-x86_64-cuda-$CUDA_VARIANT"

fetch "$source_base/entrypoint.sh" -o /opt/strata/entrypoint.sh
fetch "$source_base/healthcheck.sh" -o /opt/strata/healthcheck.sh
fetch "$source_base/strata-wrapper.sh" -o /opt/strata/strata-wrapper.sh
# Accept launch prompts non-interactively; honour DRAFTING (mtp | dflash2 | auto | off) and optional PLE (default | bf16 | q4 | q8).
sed -i 's/^set -- launch --no-tui /set -- launch --no-tui --yes /' /opt/strata/entrypoint.sh
grep -q '^set -- launch --no-tui --yes ' /opt/strata/entrypoint.sh
sed -i '/^\[ -n "\${DRAFTING:-}" \]/a [ -n "${PLE:-}" ] && { set -- "$@" --ple "$PLE"; have=1; }' /opt/strata/entrypoint.sh
grep -q -- '--ple "\$PLE"' /opt/strata/entrypoint.sh
sh -n /opt/strata/entrypoint.sh
chmod 0755 /opt/strata/entrypoint.sh /opt/strata/healthcheck.sh /opt/strata/strata-wrapper.sh
test -x /opt/strata/terminal/bin/strata
q4_dir="/opt/strata/components/shapes/q4_lite/engine/$Q4_LITE_VERSION-linux-x86_64-cuda-$CUDA_VARIANT"
test -x "$q4_dir/strata"

# Prefer the minimum driver declared by the package itself over the build arg.
package_driver=$(/opt/strata/terminal/python/bin/python3 -I -c '
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    print((json.load(handle).get("min_driver") or {}).get("nvidia") or "")
' "$q4_dir/engine-component.json")
if [ -n "$package_driver" ]; then MIN_NVIDIA_DRIVER=$package_driver; fi

cat > /opt/strata/component-versions.env <<VERSIONS
STRATA_VERSION=$STRATA_VERSION
CONTROL_VERSION=$CONTROL_VERSION
CONTROL_RELEASE_VERSION=$CONTROL_RELEASE_VERSION
Q4_LITE_VERSION=$Q4_LITE_VERSION
Q4_LITE_RELEASE_VERSION=$Q4_LITE_RELEASE_VERSION
ENGINE_VERSION=$ENGINE_VERSION
ENGINE_RELEASE_VERSION=$ENGINE_RELEASE_VERSION
CUDA_VARIANT=$CUDA_VARIANT
MIN_NVIDIA_DRIVER=$MIN_NVIDIA_DRIVER
VERSIONS
sh -n /opt/strata/component-versions.env
SH

# Control can reject its own isolated Qwen4 MTP setup commands (#7870).
RUN /opt/strata/terminal/python/bin/python3 - <<'PY'
from pathlib import Path

setup = Path("/opt/strata/terminal/setup.py")
source = setup.read_text(encoding="utf-8")
before = (
    '        if not hy4_tok and (len(argv) < 2 or os.path.normcase(argv[0]) != os.path.normcase(sys.executable) or argv[1] == "-m" or\n'
    '                Path(argv[1]).resolve().parent not in'
)
after = (
    '        # Qwen4 invokes its bundled MTP tools with Python isolation.\n'
    '        mtp_tools = {"mtp_fetch.py", "mtp_pack.py", "mtp_rt.py"}\n'
    '        isolated_mtp = (len(argv) >= 4 and argv[1:3] == ["-I", "-B"]\n'
    '                        and Path(argv[3]).resolve().parent == (ROOT / "tools").resolve()\n'
    '                        and Path(argv[3]).resolve().name in mtp_tools)\n'
    '        script_index = 3 if isolated_mtp else 1\n'
    '        if not hy4_tok and (len(argv) <= script_index or os.path.normcase(argv[0]) != os.path.normcase(sys.executable) or argv[script_index] == "-m" or\n'
    '                Path(argv[script_index]).resolve().parent not in'
)
if source.count(before) != 1:
    raise SystemExit("Control setup.py differs from the expected source")
patched = source.replace(before, after, 1)
compile(patched, str(setup), "exec")
setup.write_text(patched, encoding="utf-8")
PY

# Shared generation defaults for both model profiles.
COPY container-generation-defaults.py /opt/strata/terminal/serve/container_generation_defaults.py
COPY patch-generation-defaults.py /tmp/patch-generation-defaults.py
COPY test-generation-defaults.py /opt/strata/terminal/test_generation_defaults.py
RUN /opt/strata/terminal/python/bin/python3 /tmp/patch-generation-defaults.py \
    && cd /opt/strata/terminal \
    && python=/opt/strata/terminal/python/bin/python3 \
    && "$python" -m unittest test_generation_defaults \
    && rm /opt/strata/terminal/test_generation_defaults.py /tmp/patch-generation-defaults.py

FROM ubuntu:24.04 AS runtime

ARG CUDA_VARIANT
ARG STRATA_VERSION
ARG CONTROL_VERSION
ARG Q4_LITE_VERSION
ARG ENGINE_VERSION

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates libatomic1 libgomp1 libnuma1 tini zlib1g \
    && rm -rf /var/lib/apt/lists/*

COPY --from=release /opt/strata/ /opt/strata/
COPY driver-preflight.sh /opt/strata/driver-preflight.sh
RUN chmod 0755 /opt/strata/driver-preflight.sh \
    && sh -n /opt/strata/driver-preflight.sh
RUN ln -s /opt/strata/strata-wrapper.sh /usr/local/bin/strata \
    && strata launch --help >/dev/null

ENV STRATA_COMPONENTS_DIR=/opt/strata/components \
    STRATA_INSTALL_DIR=/data/install \
    XDG_STATE_HOME=/data/state \
    XDG_CONFIG_HOME=/data/config \
    HOME=/data/home \
    LANG=C.UTF-8 \
    PYTHONUNBUFFERED=1 \
    PYTHONNOUSERSITE=1 \
    STRATA_IN_DOCKER=1 \
    NVIDIA_VISIBLE_DEVICES=all \
    NVIDIA_DRIVER_CAPABILITIES=compute,utility \
    PORT=8080

LABEL org.opencontainers.image.title="strata-qwen4-3090" \
      org.opencontainers.image.version="$STRATA_VERSION" \
      io.strata.control-version="$CONTROL_VERSION" \
      io.strata.q4-lite-version="$Q4_LITE_VERSION" \
      io.strata.engine-version="$ENGINE_VERSION" \
      io.strata.cuda-variant="$CUDA_VARIANT"

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=8s --start-period=2h --retries=3 CMD ["/opt/strata/healthcheck.sh"]
ENTRYPOINT ["/usr/bin/tini", "--", "/opt/strata/driver-preflight.sh", "/opt/strata/entrypoint.sh"]
CMD ["run"]



FROM runtime AS unsloth

FROM runtime AS swift

RUN apt-get update \
    && apt-get install -y --no-install-recommends python3-venv \
    && rm -rf /var/lib/apt/lists/*
# Isolate Swift data; leave drafting selection to swift-entrypoint.sh (DRAFTING env).
RUN sed -i 's@/data@/data/swift@g' /opt/strata/entrypoint.sh /opt/strata/healthcheck.sh /opt/strata/strata-wrapper.sh \
    && grep -Fq 'set -- launch --no-tui --yes ' /opt/strata/entrypoint.sh \
    && sh -n /opt/strata/entrypoint.sh

ENV STRATA_INSTALL_DIR=/data/swift/install \
    XDG_STATE_HOME=/data/swift/state \
    XDG_CONFIG_HOME=/data/swift/config \
    HOME=/data/swift/home

RUN python3 -m venv /opt/swift-hf \
    && /opt/swift-hf/bin/pip install --no-cache-dir "huggingface_hub==0.36.0"
COPY swift-download.py swift-entrypoint.sh swift-catalog.py swift-patch-setup.py /opt/strata/
RUN /opt/strata/terminal/python/bin/python3 /opt/strata/swift-patch-setup.py
RUN cat /opt/strata/swift-catalog.py >> /opt/strata/terminal/strata_control/qwen4_family.py \
    && /opt/strata/terminal/python/bin/python3 -m py_compile /opt/strata/terminal/strata_control/qwen4_family.py
RUN chmod 0755 /opt/strata/swift-entrypoint.sh \
    && sh -n /opt/strata/swift-entrypoint.sh \
    && /opt/swift-hf/bin/python -m py_compile /opt/strata/swift-download.py
ENV HF_HOME=/data/swift/hf
ENTRYPOINT ["/usr/bin/tini", "--", "/opt/strata/driver-preflight.sh", "/opt/strata/swift-entrypoint.sh"]
CMD ["run"]



FROM runtime AS thinkingcap

RUN apt-get update \
    && apt-get install -y --no-install-recommends python3-venv \
    && rm -rf /var/lib/apt/lists/*
# Isolate ThinkingCap data; leave drafting selection to thinkingcap-entrypoint.sh (DRAFTING env).
RUN sed -i 's@/data@/data/thinkingcap@g' /opt/strata/entrypoint.sh /opt/strata/healthcheck.sh /opt/strata/strata-wrapper.sh \
    && grep -Fq 'set -- launch --no-tui --yes ' /opt/strata/entrypoint.sh \
    && sh -n /opt/strata/entrypoint.sh

ENV STRATA_INSTALL_DIR=/data/thinkingcap/install \
    XDG_STATE_HOME=/data/thinkingcap/state \
    XDG_CONFIG_HOME=/data/thinkingcap/config \
    HOME=/data/thinkingcap/home

RUN python3 -m venv /opt/thinkingcap-hf \
    && /opt/thinkingcap-hf/bin/pip install --no-cache-dir "huggingface_hub==0.36.0"
COPY thinkingcap-download.py thinkingcap-entrypoint.sh thinkingcap-catalog.py thinkingcap-patch-setup.py /opt/strata/
RUN /opt/strata/terminal/python/bin/python3 /opt/strata/thinkingcap-patch-setup.py
RUN cat /opt/strata/thinkingcap-catalog.py >> /opt/strata/terminal/strata_control/qwen4_family.py \
    && /opt/strata/terminal/python/bin/python3 -m py_compile /opt/strata/terminal/strata_control/qwen4_family.py
RUN chmod 0755 /opt/strata/thinkingcap-entrypoint.sh \
    && sh -n /opt/strata/thinkingcap-entrypoint.sh \
    && /opt/thinkingcap-hf/bin/python -m py_compile /opt/strata/thinkingcap-download.py
ENV HF_HOME=/data/thinkingcap/hf
ENTRYPOINT ["/usr/bin/tini", "--", "/opt/strata/driver-preflight.sh", "/opt/strata/thinkingcap-entrypoint.sh"]
CMD ["run"]



FROM unsloth AS default
