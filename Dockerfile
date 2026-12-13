FROM ubuntu:24.04 AS release

# Use the official binary packages. The general engine is used by the upstream
# Docker startup check. The q4_lite engine serves the Qwen4 GGUF.
ARG CUDA_VARIANT=cuda12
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
source_base=https://raw.githubusercontent.com/Niko1221/Strata/v0.2.26/tools/docker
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

unpack v0.2.26 strata-control-0.1.74-linux-x86_64.tar.gz strata /opt/strata/terminal
unpack v0.2.26 "strata-q4-lite-0.1.74-linux-x86_64-cuda-$CUDA_VARIANT.tar.gz" engine-component.json \
    "/opt/strata/components/shapes/q4_lite/engine/0.1.74-linux-x86_64-cuda-$CUDA_VARIANT"
unpack v0.2.25 "strata-engine-0.1.73-linux-x86_64-cuda-$CUDA_VARIANT.tar.gz" engine-component.json \
    "/opt/strata/components/engine/0.1.73-linux-x86_64-cuda-$CUDA_VARIANT"

fetch "$source_base/entrypoint.sh" -o /opt/strata/entrypoint.sh
fetch "$source_base/healthcheck.sh" -o /opt/strata/healthcheck.sh
fetch "$source_base/strata-wrapper.sh" -o /opt/strata/strata-wrapper.sh
# Force Qwen4's native draft layer instead of leaving it to the Auto policy.
sed -i 's/^set -- launch --no-tui /set -- launch --no-tui --yes --mtp on /' /opt/strata/entrypoint.sh
grep -q '^set -- launch --no-tui --yes --mtp on ' /opt/strata/entrypoint.sh
sh -n /opt/strata/entrypoint.sh
chmod 0755 /opt/strata/entrypoint.sh /opt/strata/healthcheck.sh /opt/strata/strata-wrapper.sh
test -x /opt/strata/terminal/bin/strata
test -x "/opt/strata/components/shapes/q4_lite/engine/0.1.74-linux-x86_64-cuda-$CUDA_VARIANT/strata"
SH

# Control 0.1.74 rejects its own isolated Qwen4 MTP setup commands (#7870).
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
    raise SystemExit("Control setup.py differs from the expected 0.1.74 source")
patched = source.replace(before, after, 1)
compile(patched, str(setup), "exec")
setup.write_text(patched, encoding="utf-8")
PY

FROM ubuntu:24.04 AS unsloth

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates libatomic1 libgomp1 libnuma1 tini zlib1g \
    && rm -rf /var/lib/apt/lists/*

COPY --from=release /opt/strata/ /opt/strata/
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

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=8s --start-period=2h --retries=3 CMD ["/opt/strata/healthcheck.sh"]
ENTRYPOINT ["/usr/bin/tini", "--", "/opt/strata/entrypoint.sh"]
CMD ["run"]


# Separate experimental Swift build; the default stage below remains Unsloth.
FROM ubuntu:24.04 AS swift-release

# Use the official binary packages. The general engine is used by the upstream
# Docker startup check. The q4_lite engine serves the Qwen4 GGUF.
ARG CUDA_VARIANT=cuda12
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
source_base=https://raw.githubusercontent.com/Niko1221/Strata/v0.2.29/tools/docker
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

unpack v0.2.29 strata-control-0.1.77-linux-x86_64.tar.gz strata /opt/strata/terminal
unpack v0.2.29 "strata-q4-lite-0.1.77-linux-x86_64-cuda-$CUDA_VARIANT.tar.gz" engine-component.json \
    "/opt/strata/components/shapes/q4_lite/engine/0.1.77-linux-x86_64-cuda-$CUDA_VARIANT"
unpack v0.2.25 "strata-engine-0.1.73-linux-x86_64-cuda-$CUDA_VARIANT.tar.gz" engine-component.json \
    "/opt/strata/components/engine/0.1.73-linux-x86_64-cuda-$CUDA_VARIANT"

fetch "$source_base/entrypoint.sh" -o /opt/strata/entrypoint.sh
fetch "$source_base/healthcheck.sh" -o /opt/strata/healthcheck.sh
fetch "$source_base/strata-wrapper.sh" -o /opt/strata/strata-wrapper.sh
# Force Qwen4's native draft layer instead of leaving it to the Auto policy.
sed -i 's/^set -- launch --no-tui /set -- launch --no-tui --yes --mtp "${SWIFT_MTP_MODE:-on}" /' /opt/strata/entrypoint.sh
grep -Fq 'set -- launch --no-tui --yes --mtp "${SWIFT_MTP_MODE:-on}" ' /opt/strata/entrypoint.sh
sh -n /opt/strata/entrypoint.sh
chmod 0755 /opt/strata/entrypoint.sh /opt/strata/healthcheck.sh /opt/strata/strata-wrapper.sh
# Keep all Swift runtime state in its own subtree of the existing bind mount.
sed -i 's@/data@/data/swift@g' /opt/strata/entrypoint.sh /opt/strata/healthcheck.sh /opt/strata/strata-wrapper.sh
sh -n /opt/strata/entrypoint.sh
test -x /opt/strata/terminal/bin/strata
test -x "/opt/strata/components/shapes/q4_lite/engine/0.1.77-linux-x86_64-cuda-$CUDA_VARIANT/strata"
SH

FROM ubuntu:24.04 AS swift

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates python3-venv libatomic1 libgomp1 libnuma1 tini zlib1g \
    && rm -rf /var/lib/apt/lists/*

COPY --from=swift-release /opt/strata/ /opt/strata/
RUN ln -s /opt/strata/strata-wrapper.sh /usr/local/bin/strata \
    && strata launch --help >/dev/null

ENV STRATA_COMPONENTS_DIR=/opt/strata/components \
    STRATA_INSTALL_DIR=/data/swift/install \
    XDG_STATE_HOME=/data/swift/state \
    XDG_CONFIG_HOME=/data/swift/config \
    HOME=/data/swift/home \
    LANG=C.UTF-8 \
    PYTHONUNBUFFERED=1 \
    PYTHONNOUSERSITE=1 \
    STRATA_IN_DOCKER=1 \
    NVIDIA_VISIBLE_DEVICES=all \
    NVIDIA_DRIVER_CAPABILITIES=compute,utility \
    PORT=8080

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=8s --start-period=2h --retries=3 CMD ["/opt/strata/healthcheck.sh"]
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
ENTRYPOINT ["/usr/bin/tini", "--", "/opt/strata/swift-entrypoint.sh"]
CMD ["run"]


# Preserve the default for plain docker build.
FROM unsloth AS default
