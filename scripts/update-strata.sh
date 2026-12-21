#!/bin/sh
# Resolve the newest published Strata components from upstream's update feed and
# write the resolved pins into .env, so `docker compose build` always uses them.
#
# Usage: scripts/update-strata.sh [--check | --dry-run] [--build]
#                                 [--env-file PATH] [--feed FILE]
#
#   --check          print the table; exit 10 if updates exist, 0 if up to date
#   --dry-run        print the table; write nothing
#   --build          after writing, run `docker compose build`
#   --env-file PATH  env file to read/update (default: .env at the repo root,
#                    created from .env.example when missing)
#   --feed FILE      read the feed from a local file instead of the network
#
# Environment:
#   STRATA_CUDA_VARIANT  cuda12 | cuda13 (else read from the env file, else cuda12)
#   STRATA_REQUIRE_ARCH  GPU arch the q4_lite engine must support (default sm_86)
#   STRATA_FEED_URL      feed URL override
set -eu

script_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
repo_root=$(CDPATH='' cd -- "$script_dir/.." && pwd)

env_file=$repo_root/.env
default_env=1
feed_file=
mode=write
build=0

usage() {
    sed -n '2,19p' "$0" | sed 's/^# \{0,1\}//'
}

while [ $# -gt 0 ]; do
    case "$1" in
        --check) mode=check ;;
        --dry-run) mode=dry ;;
        --build) build=1 ;;
        --env-file)
            [ $# -ge 2 ] || { echo "update-strata: --env-file needs a path" >&2; exit 2; }
            env_file=$2; default_env=0; shift ;;
        --feed)
            [ $# -ge 2 ] || { echo "update-strata: --feed needs a file" >&2; exit 2; }
            feed_file=$2; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "update-strata: unknown argument: $1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

if [ "$build" = 1 ] && [ "$mode" != write ]; then
    echo "update-strata: --build cannot be combined with --check/--dry-run" >&2
    exit 2
fi

command -v python3 >/dev/null 2>&1 || { echo "update-strata: python3 is required" >&2; exit 2; }

# Without an env file, writing modes create it from .env.example; read-only
# modes just read the example so nothing is created.
read_file=$env_file
if [ ! -f "$env_file" ]; then
    if [ ! -f "$repo_root/.env.example" ]; then
        echo "update-strata: $env_file is missing and .env.example was not found" >&2
        exit 2
    fi
    if [ "$mode" = write ]; then
        cp "$repo_root/.env.example" "$env_file"
        echo "Created $env_file from .env.example"
    else
        read_file=$repo_root/.env.example
    fi
fi

feed_url=${STRATA_FEED_URL:-https://github.com/Niko1221/Strata/releases/latest/download/strata-feed.json}

status=0
python3 -I - "$env_file" "$read_file" "$mode" "$feed_file" "$feed_url" <<'PY' || status=$?
import json
import os
import re
import shutil
import sys
import urllib.request

env_file, read_file, mode, feed_file, feed_url = sys.argv[1:6]
PLATFORM = "linux-x86_64"


def die(message):
    print(f"update-strata: ERROR: {message}", file=sys.stderr)
    sys.exit(1)


def vkey(text):
    return tuple(int(part) for part in re.findall(r"\d+", str(text)))


def newest(packages):
    return max(packages, key=lambda pkg: vkey(pkg["version"]))


def release_tag(url, app_version):
    """Release version (no leading v) that holds an asset url."""
    match = re.search(r"/releases/download/v?([^/]+)/", url)
    if match:
        return match.group(1)
    if "://" in url:
        die(f"cannot find a release tag in asset url {url}")
    return app_version  # relative url: asset of release v{app.version}


def parse_env(lines):
    values = {}
    for line in lines:
        match = re.match(r"\s*(?:export\s+)?([A-Za-z_][A-Za-z0-9_]*)=(.*)$", line.rstrip("\n"))
        if match:
            values[match.group(1)] = match.group(2).strip().strip("\"'")
    return values


# Feed ------------------------------------------------------------------
try:
    if feed_file:
        with open(feed_file, encoding="utf-8") as handle:
            feed = json.load(handle)
    else:
        request = urllib.request.Request(feed_url, headers={"User-Agent": "update-strata/1"})
        with urllib.request.urlopen(request, timeout=30) as response:
            feed = json.load(response)
except (OSError, ValueError) as exc:
    die(f"cannot read feed ({feed_file or feed_url}): {exc}")

with open(read_file, encoding="utf-8") as handle:
    env_lines = handle.readlines()
current = parse_env(env_lines)

variant = os.environ.get("STRATA_CUDA_VARIANT") or current.get("STRATA_CUDA_VARIANT") or "cuda12"
require_arch = os.environ.get("STRATA_REQUIRE_ARCH") or "sm_86"

try:
    app_version = str(feed["app"]["version"])
    control_packages = [p for p in feed["control"]["packages"] if p.get("platform") == PLATFORM]
    engine_packages = [p for p in feed["engine"]["packages"]
                       if p.get("platform") == PLATFORM and p.get("variant") == variant]
    q4_packages = [p for p in feed["shape_engines"]["packages"]
                   if p.get("shape") == "q4_lite" and p.get("platform") == PLATFORM
                   and p.get("variant") == variant]
except (KeyError, TypeError) as exc:
    die(f"unexpected feed layout (missing {exc})")

if not control_packages:
    die(f"feed has no control package for {PLATFORM}")
if not engine_packages:
    die(f"feed has no engine package for {PLATFORM} / variant {variant}")
if not q4_packages:
    die(f"feed has no q4_lite package for {PLATFORM} / variant {variant}")

control = control_packages[0]  # the feed lists one control version, per platform
control_version = str(control.get("version") or feed["control"]["version"])
engine = newest(engine_packages)
q4 = newest(q4_packages)

archs = q4.get("archs") or []
if require_arch not in archs:
    die(f"q4_lite {q4['version']} ({variant}) does not support {require_arch}; "
        f"it supports: {', '.join(archs) or 'none listed'}")

min_runtime = q4.get("min_runtime")
if min_runtime and vkey(min_runtime) > vkey(control_version):
    die(f"q4_lite {q4['version']} needs control >= {min_runtime}, "
        f"but the newest control is {control_version}")

resolved = {
    "STRATA_VERSION": app_version,
    "STRATA_CONTROL_VERSION": control_version,
    "STRATA_CONTROL_RELEASE_VERSION": release_tag(control["url"], app_version),
    "STRATA_Q4_LITE_VERSION": str(q4["version"]),
    "STRATA_Q4_LITE_RELEASE_VERSION": release_tag(q4["url"], app_version),
    "STRATA_ENGINE_VERSION": str(engine["version"]),
    "STRATA_ENGINE_RELEASE_VERSION": release_tag(engine["url"], app_version),
    "STRATA_MIN_NVIDIA_DRIVER": str((q4.get("min_driver") or {}).get("nvidia") or ""),
}

# Table -----------------------------------------------------------------
print(f"Feed: {feed_file or feed_url}")
print(f"Platform: {PLATFORM}   CUDA variant: {variant}   required arch: {require_arch}")
width = max(len(key) for key in resolved)
changed = []
print(f"{'KEY':<{width}}  {'OLD':<12} {'':2} NEW")
for key, new in resolved.items():
    old = current.get(key)
    mark = "=" if old == new else "->"
    if old != new:
        changed.append(key)
    print(f"{key:<{width}}  {old if old is not None else '(unset)':<12} {mark:2} {new if new else '(empty)'}")

if not changed:
    print("Up to date.")
    sys.exit(0)

if mode == "check":
    print(f"{len(changed)} update(s) available. Run scripts/update-strata.sh to apply.")
    sys.exit(10)
if mode == "dry":
    print(f"{len(changed)} update(s) available (dry run, nothing written).")
    sys.exit(0)

# Write -----------------------------------------------------------------
shutil.copy2(env_file, env_file + ".bak")
pending = {key: resolved[key] for key in changed}
written = set()
output = []
for line in env_lines:
    match = re.match(r"(\s*(?:export\s+)?)([A-Za-z_][A-Za-z0-9_]*)=", line)
    if match and match.group(2) in pending:
        output.append(f"{match.group(1)}{match.group(2)}={pending[match.group(2)]}\n")
        written.add(match.group(2))
    else:
        output.append(line)
missing = [key for key in changed if key not in written]
if missing:
    if output and not output[-1].endswith("\n"):
        output[-1] += "\n"
    output.append("\n# Added by scripts/update-strata.sh\n")
    for key in missing:
        output.append(f"{key}={resolved[key]}\n")
with open(env_file, "w", encoding="utf-8") as handle:
    handle.writelines(output)
print(f"Updated {len(changed)} key(s) in {env_file} (backup: {env_file}.bak).")
PY

if [ "$status" -ne 0 ]; then
    exit "$status"
fi

if [ "$build" = 1 ]; then
    cd "$repo_root"
    if [ "$default_env" = 1 ]; then
        exec docker compose build
    fi
    exec docker compose --env-file "$env_file" build
fi
