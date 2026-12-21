# Progress Report: Strata 0.2.36 Upgrade & RTX 3090 Optimization Benchmarking

- **Branch:** `plan/q4-3090-optimizations` (from `main` `14f0a83`)
- **Last updated:** 2026-12-20
- **Hardware:** RTX 3090 (`sm_86`, 24 GiB VRAM, driver `621.47`), 31 GiB host RAM, 677 GB free disk

---

## Wave Status Overview

| Wave | Optimization | Env / Flag | Status | Key Measured Evidence |
| --- | --- | --- | --- | --- |
| **0** | Upgrade Strata `0.2.30 → 0.2.36` + baseline harness | stock `0.2.36` / `0.1.87` / `0.1.84` | `in_progress` | Pending build & baseline run |
| **1** | Non-greedy speculative sampling (`nemochonk #1`) | `STRATA_SPEC_PROB`, `STRATA_SPEC_COUPLED`, `STRATA_SPEC_GUMBEL`, `STRATA_SPEC_MIN_TEMP` | `pending` | — |
| **2** | MTP draft head quant / 2-tier vocab (`nemochonk #6`) | `STRATA_MTP_2TIER_VOCAB`, `mtp-q4=head` | `pending` | — |
| **3** | Ampere `sm_86` perf defaults (`nv8211.hpp`) | `STRATA_SM86_PERF=1` | `pending` | — |
| **4** | Dedicated RTX 30-series Qwen4 suite (`rtx30_q4.hpp`) | `STRATA_RTX30_Q4_EXACT=1` / `STRATA_RTX30_Q4=1` | `pending` | — |
| **5** | Phase 1/2 `q4_arch_switch` flags | `STRATA_Q4_ARCH_EXACT=1` / `STRATA_Q4_ARCH=1` | `pending` | — |

---

## Notes & Findings

- `strata-q4-lite-0.1.84` is published under release tag **`v0.2.34`**, while `strata-control-0.1.87` and Docker helper scripts are under **`v0.2.36`**. Added `Q4_LITE_RELEASE_VERSION` / `STRATA_Q4_LITE_RELEASE_VERSION` to `Dockerfile`, `compose.yaml`, and `.env.example`.
- All existing Dockerfile patch anchors (`setup.py` `#7870`, `serve/server.py` `lift_reasoning_effort_arg(cfg)`, `entrypoint.sh` `set -- launch --no-tui `) verified intact on `v0.2.36`.
- Upstream `entrypoint.sh` splits `STRATA_SET` via unquoted `for kv in $STRATA_SET`, so appending `${STRATA_EXTRA_SET:-}` is safe when empty.
- **Important `0.2.36` discovery:** `terminal/serve/server.py` (`with_rtx30_exact_env`) + `qwen4_family.py` **automatically set `STRATA_RTX30_Q4_EXACT=1`** on a single discrete 20+ GiB RTX 30 (`sm_86`) GPU when neither `STRATA_RTX30_Q4` nor `STRATA_RTX30_Q4_EXACT` key is present in `os.environ`. Setting empty string `""` in `compose.yaml` disables that auto-default — fixed by omitting empty-string keys from `compose.yaml` and passing wave flags via override files during testing.
- Verified inside `strata-q4-lite-0.1.84` binary that `--mtp-q4 all|proj|head` and all target env vars (`STRATA_SPEC_PROB`, `STRATA_SPEC_COUPLED`, `STRATA_SPEC_GUMBEL`, `STRATA_SPEC_MIN_TEMP`, `STRATA_MTP_2TIER_VOCAB`, `STRATA_SM86_PERF`, `STRATA_RTX30_Q4*`, `STRATA_Q4_ARCH*`, `STRATA_Q4_OPT`) are compiled in.
- Note: `strata --help` prints a trailing `Segmentation fault (core dumped)` after outputting help text when run without CUDA/init (harmless CLI exit quirk observed in `0.1.84`).
