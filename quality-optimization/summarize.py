#!/usr/bin/env python3
"""Summarize and group llm-quickbench JSON results by effective sampling config."""
import glob
import json
import os
import statistics as st
import sys

RESULTS_DIR = "/opt/docker/llm-quickbench/results"
LOCAL_DIR = "/opt/docker/qwen4-35b-a3b-3090/quality-optimization/results"
CAT_ORDER = ["instruction", "math", "logic", "state", "code", "extraction", "tools",
             "science", "structured", "text_ops", "vision", "long_context"]


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("-")]
    paths = args or sorted(glob.glob(os.path.join(LOCAL_DIR, "*.json")))
    runs = []
    for p in paths:
        try:
            r = json.load(open(p))
        except Exception as e:
            print(f"skip {p}: {e}")
            continue
        m, s = r["meta"], r["summary"]
        um = m.get("user_meta") or {}
        def num(v, cast=float):
            try:
                return cast(float(v))
            except (TypeError, ValueError):
                return str(v)
        cfg = (
            um.get("variant") or ("swift" if "swift" in m["name"] else "unsloth"),
            um.get("quant") or ("IQ4_XS" if "swift" in m["name"] else "GSQ-RCO-Q4_K_S"),
            num(m.get("temperature")),
            num(um.get("top_p", 0.95)),
            num(um.get("top_k", 20), int),
            num(um.get("min_p", 0.0)),
            num(um.get("repetition_penalty", 1.0)),
        )
        runs.append((p, m, s, cfg))

    print(f"{'name':<58} {'T':>4} {'score':>6} {'pass':>6} {'wall':>7} {'tok':>7}")
    print("-" * 98)
    for p, m, s, cfg in sorted(runs, key=lambda x: (str(x[3]), x[1]["name"])):
        print(f"{m['name']:<58} {m['temperature']:>4} {s['overall_score']:>6.1f} "
              f"{s['overall_pass_rate']:>6.1f} {s['wall_s']:>7.1f} {s['completion_tokens_total']:>7}")

    groups = {}
    for p, m, s, cfg in runs:
        groups.setdefault(cfg, []).append((p, m, s))
    print("\n=== Grouped by config (variant, quant, T, top_p, top_k, min_p, rep) ===")
    for cfg, items in sorted(groups.items(), key=lambda kv: str(kv[0])):
        scores = [x[2]["overall_score"] for x in items]
        passes = [x[2]["overall_pass_rate"] for x in items]
        mean = st.mean(scores)
        sd = st.stdev(scores) if len(scores) > 1 else 0.0
        print(f"{cfg}  n={len(scores)}  mean={mean:.2f}  sd={sd:.2f}  "
              f"min={min(scores):.1f}  max={max(scores):.1f}  pass={st.mean(passes):.1f}%")
        cats = {}
        for c in CAT_ORDER:
            vals = [x[2]["categories"].get(c, {}).get("score") for x in items]
            vals = [v for v in vals if v is not None]
            if vals:
                cats[c] = round(st.mean(vals), 1)
        print("  cats: " + " ".join(f"{c}={cats[c]}" for c in CAT_ORDER if c in cats))


if __name__ == "__main__":
    main()
