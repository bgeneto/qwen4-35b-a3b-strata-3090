"""Optional container generation defaults; never mutate persisted model configs."""
import math
import os

FIELDS = {
    "STRATA_TEMPERATURE": ("temperature", float),
    "STRATA_TOP_P": ("top_p", float),
    "STRATA_TOP_K": ("top_k", int),
    "STRATA_MIN_P": ("min_p", float),
    "STRATA_REPETITION_PENALTY": ("repetition_penalty", float),
    "STRATA_PRESENCE_PENALTY": ("presence_penalty", float),
    "STRATA_FREQUENCY_PENALTY": ("frequency_penalty", float),
    "STRATA_PENALTY_LAST_N": ("penalty_last_n", int),
    "STRATA_SEED": ("seed", int),
}
ALIASES = {"repetition_penalty": "repeat_penalty", "penalty_last_n": "repeat_last_n"}


def apply_env_defaults(cfg, environ=None):
    env = os.environ if environ is None else environ
    updates = {}
    for name, (key, cast) in FIELDS.items():
        raw = env.get(name, "").strip()
        if not raw:
            continue
        try:
            value = cast(raw)
            if cast is float and not math.isfinite(value):
                raise ValueError
        except (ValueError, OverflowError):
            raise SystemExit(f"[strata] {name} must be a finite {cast.__name__}") from None
        updates[key] = value
    if updates:
        sampling = dict(cfg.get("sampling") or {})
        for key, value in updates.items():
            if key in ALIASES:
                sampling.pop(ALIASES[key], None)
            sampling[key] = value
        cfg["sampling"] = sampling
    effort = env.get("STRATA_REASONING_EFFORT", "").strip().lower()
    if effort:
        if effort not in {"none", "off", "low", "medium", "high", "xhigh", "max"}:
            raise SystemExit("[strata] STRATA_REASONING_EFFORT: none/off, low, medium, high, xhigh or max")
        cfg["reasoning_effort"] = {"off": "none", "max": "xhigh"}.get(effort, effort)
    mtp_spec_raw = env.get("STRATA_MTP_SPEC", "").strip()
    mtp_spec = None
    if mtp_spec_raw:
        try:
            mtp_spec = int(mtp_spec_raw)
        except ValueError:
            raise SystemExit("[strata] STRATA_MTP_SPEC must be an integer 1..8") from None
        if not 1 <= mtp_spec <= 8:
            raise SystemExit("[strata] STRATA_MTP_SPEC must be an integer 1..8")
        cfg["qwen4_mtp_spec"] = mtp_spec
    if updates or effort or mtp_spec is not None:
        extras = {}
        if effort:
            extras["reasoning_effort"] = cfg["reasoning_effort"]
        if mtp_spec is not None:
            extras["qwen4_mtp_spec"] = mtp_spec
        print("[strata] container generation defaults: " + ", ".join(
            f"{k}={v}" for k, v in {**updates, **extras}.items()), flush=True)
