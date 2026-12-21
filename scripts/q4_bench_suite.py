#!/usr/bin/env python3
"""Local OpenAI-compatible smoke and benchmark harness for qwen4-35b-a3b-strata-3090.

Uses Python standard library only (urllib, json, time, subprocess).
Reads API key from --api-key, STRATA_API_KEY env var, or ./strata-data/state/api-key.
"""
from __future__ import annotations

import argparse
import json
import os
import statistics
import subprocess
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path


def resolve_api_key(explicit: str | None) -> str:
    if explicit:
        return explicit.strip()
    env_key = os.environ.get("STRATA_API_KEY", "").strip()
    if env_key:
        return env_key
    for candidate in (
        Path("strata-data/state/api-key"),
        Path("strata-data/config/api-key"),
    ):
        if candidate.is_file():
            key = candidate.read_text(encoding="utf-8").strip()
            if key:
                return key
    return ""


def gpu_vram_info() -> dict:
    try:
        out = subprocess.check_output(
            [
                "nvidia-smi",
                "--query-gpu=name,memory.used,memory.free,memory.total,utilization.gpu",
                "--format=csv,noheader,nounits",
            ],
            text=True,
            timeout=5,
        ).strip()
        line = out.splitlines()[0]
        parts = [p.strip() for p in line.split(",")]
        return {
            "name": parts[0],
            "mem_used_mib": int(parts[1]),
            "mem_free_mib": int(parts[2]),
            "mem_total_mib": int(parts[3]),
            "util_gpu_pct": int(parts[4]),
        }
    except Exception as exc:  # noqa: BLE001
        return {"error": str(exc)}


def http_json(url: str, key: str, payload: dict | None = None, timeout: float = 300.0) -> tuple[int, dict, float]:
    headers = {"Accept": "application/json"}
    if key:
        headers["Authorization"] = f"Bearer {key}"
    data = None
    if payload is not None:
        headers["Content-Type"] = "application/json"
        data = json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(url, data=data, headers=headers, method="POST" if data is not None else "GET")
    t0 = time.perf_counter()
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            body = resp.read().decode("utf-8")
            elapsed = time.perf_counter() - t0
            return resp.status, json.loads(body), elapsed
    except urllib.error.HTTPError as exc:
        body = exc.read().decode("utf-8", errors="replace")
        elapsed = time.perf_counter() - t0
        try:
            parsed = json.loads(body)
        except json.JSONDecodeError:
            parsed = {"raw": body}
        return exc.code, parsed, elapsed


def stream_completion(url: str, key: str, payload: dict, timeout: float = 300.0) -> dict:
    headers = {
        "Content-Type": "application/json",
        "Accept": "text/event-stream",
    }
    if key:
        headers["Authorization"] = f"Bearer {key}"
    body = json.dumps({**payload, "stream": True, "stream_options": {"include_usage": True}}).encode("utf-8")
    req = urllib.request.Request(url, data=body, headers=headers, method="POST")
    t0 = time.perf_counter()
    ttft = None
    text_parts: list[str] = []
    reasoning_parts: list[str] = []
    usage = None
    finish_reason = None
    chunks = 0
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        if resp.status != 200:
            raise RuntimeError(f"HTTP {resp.status}")
        for raw_line in resp:
            line = raw_line.decode("utf-8", errors="replace").strip()
            if not line.startswith("data:"):
                continue
            data_str = line[5:].strip()
            if data_str == "[DONE]":
                break
            if not data_str:
                continue
            evt = json.loads(data_str)
            chunks += 1
            if evt.get("usage"):
                usage = evt["usage"]
            choices = evt.get("choices") or []
            if choices:
                delta = choices[0].get("delta") or {}
                c = delta.get("content") or ""
                r = delta.get("reasoning_content") or delta.get("reasoning") or ""
                if (c or r) and ttft is None:
                    ttft = time.perf_counter() - t0
                if c:
                    text_parts.append(c)
                if r:
                    reasoning_parts.append(r)
                if choices[0].get("finish_reason"):
                    finish_reason = choices[0]["finish_reason"]
    wall = time.perf_counter() - t0
    gen_time = max(wall - (ttft or 0.0), 1e-6)
    comp_tokens = (usage or {}).get("completion_tokens") or max(len("".join(text_parts) + "".join(reasoning_parts)) // 4, 1)
    prompt_tokens = (usage or {}).get("prompt_tokens")
    return {
        "wall_s": wall,
        "ttft_s": ttft,
        "gen_s": gen_time,
        "completion_tokens": comp_tokens,
        "prompt_tokens": prompt_tokens,
        "tok_s_wall": comp_tokens / max(wall, 1e-6),
        "tok_s_gen": comp_tokens / gen_time,
        "chunks": chunks,
        "finish_reason": finish_reason,
        "content": "".join(text_parts),
        "reasoning": "".join(reasoning_parts),
        "usage": usage,
    }


def detect_model(base_url: str, key: str) -> str:
    status, body, _ = http_json(f"{base_url}/v1/models", key, timeout=30)
    if status != 200:
        raise RuntimeError(f"GET /v1/models failed: HTTP {status} {body}")
    models = body.get("data") or []
    if not models:
        raise RuntimeError(f"No models returned by /v1/models: {body}")
    return models[0]["id"]


def run_smoke(base_url: str, key: str) -> bool:
    results: list[tuple[str, bool, str]] = []

    def record(name: str, ok: bool, detail: str) -> None:
        results.append((name, ok, detail))
        tag = "PASS" if ok else "FAIL"
        print(f"[{tag}] {name}: {detail}")

    # 1. GET /health
    try:
        st, body, dt = http_json(f"{base_url}/health", "", timeout=15)
        record("health", st == 200, f"HTTP {st} ({dt*1000:.0f} ms) {body}")
    except Exception as exc:  # noqa: BLE001
        record("health", False, str(exc))

    # 2. GET /v1/models
    model = ""
    try:
        model = detect_model(base_url, key)
        record("models", True, f"model={model}")
    except Exception as exc:  # noqa: BLE001
        record("models", False, str(exc))
        return False

    chat_url = f"{base_url}/v1/chat/completions"

    # 3. Greedy completion
    try:
        st, body, dt = http_json(
            chat_url,
            key,
            {
                "model": model,
                "messages": [{"role": "user", "content": "Reply with the exact word PONG and nothing else."}],
                "temperature": 0.0,
                "max_tokens": 64,
                "reasoning_effort": "none",
            },
        )
        msg = (body.get("choices") or [{}])[0].get("message") or {}
        text = (msg.get("content") or "").strip()
        toks = (body.get("usage") or {}).get("completion_tokens")
        record("greedy_temp0", st == 200 and len(text) > 0, f"HTTP {st}, toks={toks}, {dt:.2f}s, text={text[:80]!r}")
    except Exception as exc:  # noqa: BLE001
        record("greedy_temp0", False, str(exc))

    # 4. Sampled completion (0.7)
    try:
        st, body, dt = http_json(
            chat_url,
            key,
            {
                "model": model,
                "messages": [{"role": "user", "content": "Write one concise sentence about oceans."}],
                "temperature": 0.7,
                "top_p": 0.8,
                "top_k": 20,
                "min_p": 0.05,
                "max_tokens": 64,
                "reasoning_effort": "none",
            },
        )
        msg = (body.get("choices") or [{}])[0].get("message") or {}
        text = (msg.get("content") or "").strip()
        toks = (body.get("usage") or {}).get("completion_tokens")
        record("sampled_0.7", st == 200 and len(text) > 0, f"HTTP {st}, toks={toks}, {dt:.2f}s, text={text[:80]!r}")
    except Exception as exc:  # noqa: BLE001
        record("sampled_0.7", False, str(exc))

    # 5. High-temp sampled completion (1.0, min_p=0.005)
    try:
        st, body, dt = http_json(
            chat_url,
            key,
            {
                "model": model,
                "messages": [{"role": "user", "content": "Write one vivid sentence about a lighthouse."}],
                "temperature": 1.0,
                "min_p": 0.005,
                "max_tokens": 64,
                "reasoning_effort": "none",
            },
        )
        msg = (body.get("choices") or [{}])[0].get("message") or {}
        text = (msg.get("content") or "").strip()
        toks = (body.get("usage") or {}).get("completion_tokens")
        record("sampled_1.0", st == 200 and len(text) > 0, f"HTTP {st}, toks={toks}, {dt:.2f}s, text={text[:80]!r}")
    except Exception as exc:  # noqa: BLE001
        record("sampled_1.0", False, str(exc))

    # 6. Streaming SSE
    try:
        res = stream_completion(
            chat_url,
            key,
            {
                "model": model,
                "messages": [{"role": "user", "content": "Count from 1 to 10 separated by spaces."}],
                "temperature": 0.0,
                "max_tokens": 64,
                "reasoning_effort": "none",
            },
        )
        ok = res["chunks"] > 0 and len(res["content"].strip()) > 0
        record(
            "stream_sse",
            ok,
            f"chunks={res['chunks']}, toks={res['completion_tokens']}, ttft={res['ttft_s'] or 0:.3f}s, tok/s={res['tok_s_gen']:.1f}, text={res['content'].strip()[:60]!r}",
        )
    except Exception as exc:  # noqa: BLE001
        record("stream_sse", False, str(exc))

    # 7. Structured JSON
    try:
        st, body, dt = http_json(
            chat_url,
            key,
            {
                "model": model,
                "messages": [
                    {
                        "role": "user",
                        "content": 'Return only valid JSON with keys "status" (string "ok") and "count" (integer 3).',
                    }
                ],
                "response_format": {"type": "json_object"},
                "temperature": 0.0,
                "max_tokens": 96,
                "reasoning_effort": "none",
            },
        )
        msg = (body.get("choices") or [{}])[0].get("message") or {}
        text = (msg.get("content") or "").strip()
        parsed = json.loads(text)
        ok = st == 200 and isinstance(parsed, dict) and "status" in parsed and "count" in parsed
        record("json_object", ok, f"HTTP {st}, {dt:.2f}s, parsed={parsed}")
    except Exception as exc:  # noqa: BLE001
        record("json_object", False, str(exc))

    # 8. Reasoning (high)
    try:
        st, body, dt = http_json(
            chat_url,
            key,
            {
                "model": model,
                "messages": [{"role": "user", "content": "What is 17 * 23? Answer concisely with the final number."}],
                "temperature": 0.0,
                "max_tokens": 256,
                "reasoning_effort": "high",
            },
        )
        msg = (body.get("choices") or [{}])[0].get("message") or {}
        text = (msg.get("content") or "").strip()
        reas = (msg.get("reasoning_content") or msg.get("reasoning") or "").strip()
        ok = st == 200 and ("391" in text or len(text) > 0)
        record(
            "reasoning_high",
            ok,
            f"HTTP {st}, {dt:.2f}s, reas_len={len(reas)}, answer={text[:80]!r}",
        )
    except Exception as exc:  # noqa: BLE001
        record("reasoning_high", False, str(exc))

    passed = sum(1 for _, ok, _ in results if ok)
    print(f"SMOKE SUMMARY: {passed}/{len(results)} passed")
    return passed == len(results)


PROSE_PROMPT = (
    "Explain how a modern hybrid state-space and sparse mixture-of-experts transformer "
    "processes a long technical document. Cover token routing, recurrent state updates, "
    "periodic full attention, KV-cache memory trade-offs, and speculative decoding with "
    "a multi-token prediction head. Write clear, detailed technical prose."
)

CODING_PROMPT = (
    "Refactor the following Python module to add type annotations, proper context-manager "
    "resource cleanup, structured error handling, retry with exponential backoff, and a "
    "concise docstring for every public function. Output the complete refactored Python code.\n\n"
    "```python\n"
    "import json, urllib.request, time\n\n"
    "def fetch_items(url, api_key, retries=3):\n"
    "    for i in range(retries):\n"
    "        req = urllib.request.Request(url, headers={'Authorization': 'Bearer ' + api_key})\n"
    "        resp = urllib.request.urlopen(req, timeout=10)\n"
    "        data = json.loads(resp.read().decode())\n"
    "        if 'items' in data:\n"
    "            return data['items']\n"
    "        time.sleep(1)\n"
    "    return []\n\n"
    "def summarize(items):\n"
    "    out = {}\n"
    "    for it in items:\n"
    "        k = it.get('category', 'unknown')\n"
    "        out[k] = out.get(k, 0) + it.get('count', 1)\n"
    "    return out\n"
    "```\n"
)

BENCH_CASES = [
    {
        "id": "B1_greedy",
        "messages": [{"role": "user", "content": PROSE_PROMPT}],
        "max_tokens": 256,
        "params": {"temperature": 0.0, "reasoning_effort": "none"},
    },
    {
        "id": "B2a_sampled_07",
        "messages": [{"role": "user", "content": PROSE_PROMPT}],
        "max_tokens": 256,
        "params": {
            "temperature": 0.7,
            "top_p": 0.8,
            "top_k": 20,
            "min_p": 0.05,
            "reasoning_effort": "none",
        },
    },
    {
        "id": "B2b_sampled_10",
        "messages": [{"role": "user", "content": PROSE_PROMPT}],
        "max_tokens": 256,
        "params": {"temperature": 1.0, "min_p": 0.005, "reasoning_effort": "none"},
    },
    {
        "id": "B3_coding_greedy",
        "messages": [{"role": "user", "content": CODING_PROMPT}],
        "max_tokens": 384,
        "params": {"temperature": 0.0, "reasoning_effort": "none"},
    },
    {
        "id": "B3_coding_sampled",
        "messages": [{"role": "user", "content": CODING_PROMPT}],
        "max_tokens": 384,
        "params": {
            "temperature": 0.7,
            "top_p": 0.8,
            "top_k": 20,
            "min_p": 0.05,
            "reasoning_effort": "none",
        },
    },
]


PROD_CASES = [
    {
        "id": "B4_prod_prose_02",
        "messages": [{"role": "user", "content": PROSE_PROMPT}],
        "max_tokens": 256,
        "params": {
            "temperature": 0.2,
            "top_p": 0.95,
            "top_k": 20,
            "min_p": 0.05,
            "reasoning_effort": "none",
        },
    },
    {
        "id": "B5_prod_coding_02",
        "messages": [{"role": "user", "content": CODING_PROMPT}],
        "max_tokens": 384,
        "params": {
            "temperature": 0.2,
            "top_p": 0.95,
            "top_k": 20,
            "min_p": 0.05,
            "reasoning_effort": "none",
        },
    },
]


def run_bench(base_url: str, key: str, repeats: int, out_path: str | None, include_prod: bool = False) -> dict:
    model = detect_model(base_url, key)
    chat_url = f"{base_url}/v1/chat/completions"

    # Warm-up call
    print(f"Warming up model={model} ...")
    stream_completion(
        chat_url,
        key,
        {
            "model": model,
            "messages": [{"role": "user", "content": "Say hello in one sentence."}],
            "temperature": 0.0,
            "max_tokens": 32,
            "reasoning_effort": "none",
        },
    )

    vram_start = gpu_vram_info()
    case_results: dict[str, dict] = {}
    cases = BENCH_CASES + (PROD_CASES if include_prod else [])
    for case in cases:
        runs = []
        for rep in range(1, repeats + 1):
            payload = {
                "model": model,
                "messages": case["messages"],
                "max_tokens": case["max_tokens"],
                **case["params"],
            }
            if case["params"].get("temperature", 0.0) > 0:
                payload["seed"] = 1000 + rep
            res = stream_completion(chat_url, key, payload)
            run_rec = {
                "repeat": rep,
                "completion_tokens": res["completion_tokens"],
                "prompt_tokens": res["prompt_tokens"],
                "ttft_s": round(res["ttft_s"] or 0.0, 4),
                "gen_s": round(res["gen_s"], 4),
                "wall_s": round(res["wall_s"], 4),
                "tok_s_gen": round(res["tok_s_gen"], 2),
                "tok_s_wall": round(res["tok_s_wall"], 2),
                "finish_reason": res["finish_reason"],
            }
            runs.append(run_rec)
            print(
                f"  {case['id']} [{rep}/{repeats}]: {run_rec['tok_s_gen']:.2f} tok/s gen "
                f"({run_rec['tok_s_wall']:.2f} wall), {run_rec['completion_tokens']} toks, "
                f"ttft={run_rec['ttft_s']*1000:.0f} ms, wall={run_rec['wall_s']:.2f}s"
            )
        gen_vals = [r["tok_s_gen"] for r in runs]
        wall_vals = [r["tok_s_wall"] for r in runs]
        ttft_vals = [r["ttft_s"] for r in runs]
        case_results[case["id"]] = {
            "median_tok_s_gen": round(statistics.median(gen_vals), 2),
            "mean_tok_s_gen": round(statistics.mean(gen_vals), 2),
            "median_tok_s_wall": round(statistics.median(wall_vals), 2),
            "median_ttft_s": round(statistics.median(ttft_vals), 4),
            "runs": runs,
        }
        print(
            f"=> {case['id']} MEDIAN: {case_results[case['id']]['median_tok_s_gen']:.2f} tok/s gen "
            f"(wall {case_results[case['id']]['median_tok_s_wall']:.2f}, "
            f"ttft {case_results[case['id']]['median_ttft_s']*1000:.0f} ms)"
        )

    vram_end = gpu_vram_info()
    report = {
        "model": model,
        "base_url": base_url,
        "repeats": repeats,
        "vram_start": vram_start,
        "vram_end": vram_end,
        "cases": case_results,
    }
    if out_path:
        p = Path(out_path)
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
        print(f"Saved benchmark report to {p}")
    return report


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--url", default="http://127.0.0.1:8080", help="Base URL (without /v1)")
    ap.add_argument("--api-key", default=None, help="Bearer token")
    ap.add_argument("--smoke", action="store_true", help="Run smoke checks")
    ap.add_argument("--bench", action="store_true", help="Run benchmark suite")
    ap.add_argument("--repeats", type=int, default=3, help="Repeats per benchmark case")
    ap.add_argument("--include-prod", action="store_true", help="Include temp=0.2 production sampling cases")
    ap.add_argument("--out", default=None, help="Output JSON path for benchmark")
    args = ap.parse_args()

    base_url = args.url.rstrip("/")
    if base_url.endswith("/v1"):
        base_url = base_url[:-3]
    key = resolve_api_key(args.api_key)

    if not args.smoke and not args.bench:
        ap.error("Specify --smoke and/or --bench")

    if args.smoke:
        if not run_smoke(base_url, key):
            return 1
    if args.bench:
        run_bench(base_url, key, args.repeats, args.out, include_prod=args.include_prod)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
