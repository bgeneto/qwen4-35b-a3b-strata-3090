"""Install a narrowly scoped startup hook in the pinned upstream server."""
from pathlib import Path
path = Path("/opt/strata/terminal/serve/server.py")
source = path.read_text(encoding="utf-8")
anchor = "    lift_reasoning_effort_arg(cfg)\n"
if source.count(anchor) != 1:
    raise SystemExit("Unexpected Strata server startup layout")
source = source.replace(anchor, anchor + "    from serve.container_generation_defaults import apply_env_defaults\n    apply_env_defaults(cfg)\n", 1)
compile(source, str(path), "exec")
path.write_text(source, encoding="utf-8")
