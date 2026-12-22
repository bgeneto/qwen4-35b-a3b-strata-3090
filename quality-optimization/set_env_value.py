#!/usr/bin/env python3
"""Set an active KEY=VALUE line in .env (preserving all other lines)."""
import re
import sys

if len(sys.argv) != 4:
    raise SystemExit("usage: set_env_value.py <envfile> <KEY> <VALUE>")
path, key, value = sys.argv[1:4]
with open(path, encoding="utf-8") as f:
    lines = f.read().splitlines()
active = re.compile(r"^" + re.escape(key) + r"=")
found = False
out = []
for line in lines:
    if active.match(line) and not found:
        out.append(f"{key}={value}")
        found = True
    else:
        out.append(line)
if not found:
    out.append(f"{key}={value}")
with open(path, "w", encoding="utf-8") as f:
    f.write("\n".join(out) + "\n")
print(f"{key}={value}")
