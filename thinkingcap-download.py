"""Resolve ThinkingCap GGUF sources and prepare a private Strata catalog layout."""
import json
import os
from pathlib import Path

from huggingface_hub import HfApi, hf_hub_download

ROOT = Path("/data/thinkingcap/checkpoint")
UD_REPO = "bottlecapai/ThinkingCap-Qwen4-35B-A3B-GGUF"
RCO_REPO = "bottlecapai/ThinkingCap-Qwen4-35B-A3B-RCO-GGUF"
UD_QUANTS = {
    "IQ3_XXS": "UD-IQ3_XXS",
    "IQ3_S": "UD-IQ3_XXS",
    "Q3_K_XL": "UD-IQ4_XS",
    "IQ4_XS": "UD-IQ4_XS",
    "IQ4_NL": "UD-Q4_K_M",
    "Q4_K_S": "UD-Q4_K_M",
    "Q4_K_M": "UD-Q4_K_M",
    "Q4_K_XL": "UD-Q4_K_XL",
    "Q5_K_S": "UD-Q5_K_XL",
    "Q5_K_M": "UD-Q5_K_XL",
    "Q5_K_XL": "UD-Q5_K_XL",
    "Q6_K": "UD-Q6_K_XL",
    "Q6_K_XL": "UD-Q6_K_XL",
    "Q8_0": "UD-Q8_K_XL",
}
RCO_QUANTS = {
    "RCO-IQ2_S": "GSQ-RCO-IQ2_S",
    "GSQ-RCO-IQ2_S": "GSQ-RCO-IQ2_S",
    "RCO-Q2_K_XL": "GSQ-RCO-Q2_K_XL",
    "GSQ-RCO-Q2_K_XL": "GSQ-RCO-Q2_K_XL",
    "RCO-IQ3_XXS": "GSQ-RCO-IQ3_XXS",
    "GSQ-RCO-IQ3_XXS": "GSQ-RCO-IQ3_XXS",
    "RCO-IQ3_S": "GSQ-RCO-IQ3_S",
    "GSQ-RCO-IQ3_S": "GSQ-RCO-IQ3_S",
    "RCO-Q3_K_XXS": "GSQ-RCO-Q3_K_XXS",
    "GSQ-RCO-Q3_K_XXS": "GSQ-RCO-Q3_K_XXS",
    "RCO-Q3_K": "GSQ-RCO-Q3_K",
    "GSQ-RCO-Q3_K": "GSQ-RCO-Q3_K",
    "RCO-Q3_K_XL": "GSQ-RCO-Q3_K_XL",
    "GSQ-RCO-Q3_K_XL": "GSQ-RCO-Q3_K_XL",
    "RCO-Q4_K_S": "GSQ-RCO-Q4_K_S",
    "GSQ-RCO-Q4_K_S": "GSQ-RCO-Q4_K_S",
}
PLE_CATALOG = {
    "IQ4_NL": "UD-Q4_K_XL",
    "Q5_1": "UD-Q5_K_XL",
    "Q8_0": "UD-Q6_K_XL",
}
# ThinkingCap's UD repo stores PLE tables as the last shard of each quant folder
# (no engram/ directory).
UD_PLE_FILES = {
    "IQ4_NL": "IQ4_XS/ThinkingCap-Qwen4-35B-A3B-IQ4_XS-00002-of-00002.gguf",
    "Q5_1": "Q5_K_XL/ThinkingCap-Qwen4-35B-A3B-Q5_K_XL-00002-of-00002.gguf",
    "Q8_0": "Q8_0/ThinkingCap-Qwen4-35B-A3B-Q8_0-00002-of-00002.gguf",
    "BF16": "BF16/ThinkingCap-Qwen4-35B-A3B-BF16-00003-of-00003.gguf",
}
ALLOWED_PLE = {"IQ4_NL", "Q5_1", "Q8_0", "BF16"}


def selection():
    quant = os.environ.get("STRATA_MODEL_QUANT", "RCO-Q4_K_S")
    ple = os.environ.get("STRATA_PLE_QUANT", "BF16")
    if quant in UD_QUANTS and ple in ALLOWED_PLE:
        return quant, ple, UD_REPO, UD_QUANTS[quant]
    if quant in RCO_QUANTS and ple in ALLOWED_PLE:
        return quant, ple, RCO_REPO, RCO_QUANTS[quant]
    raise ValueError(f"Unsupported ThinkingCap combination: {quant} / {ple}")


def unique(files, predicate, description):
    matches = [name for name in files if predicate(name)]
    if len(matches) != 1:
        raise RuntimeError(f"Expected exactly one {description}; found {matches}")
    return matches[0]


def resolve_core(quant, files):
    if quant in UD_QUANTS:
        core = f"{quant}/ThinkingCap-Qwen4-35B-A3B-{quant}-00001-of-00002.gguf"
    else:
        rco_name = quant.removeprefix("GSQ-").removeprefix("RCO-")
        core = f"ThinkingCap-Qwen4-35B-A3B-RCO-{rco_name}-00001-of-00002.gguf"
    if core not in files:
        raise RuntimeError(f"Missing ThinkingCap model file: {core}")
    return core


def resolve_ple(ple_quant, aux_files):
    candidate = UD_PLE_FILES.get(ple_quant)
    if candidate and candidate in aux_files:
        return candidate
    return unique(
        aux_files,
        lambda n: n.startswith(("engram/", "ngram/"))
        and n.endswith((f"-{ple_quant}.gguf", f"-{ple_quant}.gguf_file")),
        f"{ple_quant} PLE table",
    )


def resolve_projectors(aux_files):
    bf16 = [
        n for n in aux_files
        if "/" not in n and n.startswith("mmproj") and n.lower().endswith("bf16.gguf")
    ]
    if bf16:
        return bf16
    return [
        n for n in aux_files
        if "/" not in n and n.startswith("mmproj") and n.lower().endswith("f16.gguf")
    ]


def gguf_ok(path, size=None):
    try:
        with path.open("rb") as handle:
            actual = path.stat().st_size
            return handle.read(4) == b"GGUF" and actual > 1024 and (size is None or actual == size)
    except OSError:
        return False


def alias(name, target):
    link = ROOT / name
    if link == target:
        return
    if not link.exists() and not link.is_symlink():
        link.symlink_to(os.path.relpath(target, link.parent))
    if link.resolve() != target.resolve() or not gguf_ok(link):
        raise RuntimeError(f"Conflicting or invalid checkpoint alias: {link}")
    print(f"Checkpoint alias: {link.name} -> {target.relative_to(ROOT)}", flush=True)


def main():
    quant, ple_quant, repo, catalog = selection()
    ROOT.mkdir(parents=True, exist_ok=True)
    manifest = ROOT / "sources.json"
    vision = os.environ.get("VISION", "off").lower() not in ("off", "0", "false", "no")
    aux_repo = os.environ.get("STRATA_THINKINGCAP_AUX_REPO") or (
        UD_REPO if repo == RCO_REPO and ple_quant in PLE_CATALOG else repo
    )
    identity = dict(quant=quant, ple_quant=ple_quant, repo=repo, aux_repo=aux_repo)
    if manifest.exists():
        sources = json.loads(manifest.read_text())
        if any(sources.get(k) != v for k, v in identity.items()):
            raise RuntimeError(
                "Checkpoint identity changed; use a fresh ThinkingCap profile directory"
            )
    else:
        api = HfApi()
        info = api.model_info(repo, files_metadata=True)
        revision = info.sha
        aux_info = info if aux_repo == repo else api.model_info(aux_repo, files_metadata=True)
        files = {s.rfilename: s.size for s in info.siblings}
        aux_files = {s.rfilename: s.size for s in aux_info.siblings}
        core = resolve_core(quant, files)
        ple = resolve_ple(ple_quant, aux_files)
        projectors = resolve_projectors(aux_files)
        sources = dict(
            identity,
            revision=revision,
            aux_revision=aux_info.sha,
            core=core,
            ple=ple,
            projectors=projectors,
            core_size=files[core],
            ple_size=aux_files[ple],
            projector_sizes={n: aux_files[n] for n in projectors},
        )
        tmp = manifest.with_suffix(".tmp")
        tmp.write_text(json.dumps(sources, indent=2) + "\n")
        tmp.replace(manifest)

    def download(source, revision, name, size):
        # Separate repository/revision identities even if two files have the same basename.
        dest = ROOT / "downloads" / source.replace("/", "--") / revision
        path = dest / name
        if not gguf_ok(path, size):
            path = Path(hf_hub_download(source, filename=name, revision=revision, local_dir=dest))
        if not gguf_ok(path, size):
            raise RuntimeError(f"Invalid or incomplete GGUF: {path}")
        return path

    print(f"ThinkingCap {quant} / PLE {ple_quant}: {repo}@{sources['revision']}", flush=True)
    core = download(repo, sources["revision"], sources["core"], sources["core_size"])
    ple = download(aux_repo, sources["aux_revision"], sources["ple"], sources["ple_size"])
    stem = "Qwen4-35B-A3B-" + catalog
    alias(stem + "-00001-of-00002.gguf", core)
    alias(stem + "-00002-of-00002.gguf", ple)
    # Control uses the shared PLE filename before looking for a quant-specific shard.
    if ple_quant in PLE_CATALOG:
        alias("Qwen4-35B-A3B-" + PLE_CATALOG[ple_quant] + "-00002-of-00002.gguf", ple)
    else:
        alias("Qwen4-35B-A3B-ngram-BF16.gguf", ple)
    if vision:
        projector = unique(sources["projectors"], lambda n: True, "vision projector")
        target = download(
            aux_repo,
            sources["aux_revision"],
            projector,
            sources["projector_sizes"][projector],
        )
        alias("mmproj-BF16.gguf", target)
    print(f"ThinkingCap GGUF ready: {core}; PLE: {ple}", flush=True)


if __name__ == "__main__":
    main()
