"""Patch the pinned ThinkingCap-only Control setup, with fail-fast source checks."""
from pathlib import Path

path = Path("/opt/strata/terminal/setup.py")
source = path.read_text(encoding="utf-8")
start = source.index("def qwen4_gguf_file_mtp_rt(")
end = source.index("\ndef qwen4_refresh_sidecar(", start)
section = source[start:end]
old = '"--experts", "native"'
new = '"--experts", os.environ.get("STRATA_MTP_EXPERTS", "native")'
if section.count(old) != 1:
    raise SystemExit("Unexpected embedded MTP conversion command")
section = section.replace(old, new)
source = source[:start] + section + source[end:]
# Do not silently fall back to no MTP when embedded was explicitly selected.
old = 'mtp_rt = qwen4_gguf_file_mtp_rt(rt_home, model, shard1, own)'
new = (
    old
    + '\n            if mtp_rt is None and os.environ.get("STRATA_MTP_SOURCE") == "embedded":'
    + '\n                fail("ThinkingCap embedded MTP preparation failed", '
    + '"inspect the conversion error or select STRATA_MTP_SOURCE=upstream/off")'
)
if source.count(old) != 1:
    raise SystemExit("Unexpected embedded MTP installation path")
source = source.replace(old, new)
compile(source, str(path), "exec")
path.write_text(source, encoding="utf-8")
