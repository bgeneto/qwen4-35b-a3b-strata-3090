"""Resolve Swift GGUF sources and prepare a private Strata catalog layout."""
import json
import os
from pathlib import Path

from huggingface_hub import HfApi, hf_hub_download

ROOT = Path("/data/swift/checkpoint")
UD_REPO = "ukisai/Swift-Qwen4-35B-A3B-GGUF"
GSQ_REPO = "ukisai/Swift-Qwen4-35B-A3B-GSQ-RCO-GGUF"
UD_QUANTS = {"Q4_K_S": "UD-Q4_K_XL", "Q4_K_M": "UD-Q4_K_XL",
             "Q4_K_XL": "UD-Q4_K_XL", "IQ4_XS": "UD-IQ4_XS"}
GSQ_QUANTS = {"GSQ-RCO-IQ2_S", "GSQ-RCO-IQ3_XXS", "GSQ-RCO-IQ3_S"}
PLE_CATALOG = {"IQ4_NL": "UD-Q4_K_XL", "Q5_1": "UD-Q5_K_XL",
               "Q8_0": "UD-Q6_K_XL"}


def selection():
    quant = os.environ.get("STRATA_MODEL_QUANT", "GSQ-RCO-IQ3_S")
    ple = os.environ.get("STRATA_PLE_QUANT", "BF16")
    if quant in UD_QUANTS and ple in PLE_CATALOG:
        return quant, ple, UD_REPO, UD_QUANTS[quant]
    if quant in GSQ_QUANTS and ple in {"BF16", "Q8_0"}:
        return quant, ple, GSQ_REPO, quant
    raise ValueError(f"Unsupported Swift combination: {quant} / {ple}")


def unique(files, predicate, description):
    matches = [name for name in files if predicate(name)]
    if len(matches) != 1:
        raise RuntimeError(f"Expected exactly one {description}; found {matches}")
    return matches[0]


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
    aux_repo = os.environ.get("STRATA_SWIFT_AUX_REPO") or repo
    identity = dict(quant=quant, ple_quant=ple_quant, repo=repo, aux_repo=aux_repo)
    if manifest.exists():
        sources = json.loads(manifest.read_text())
        if any(sources.get(k) != v for k, v in identity.items()):
            raise RuntimeError("Checkpoint identity changed; use a fresh Swift profile directory")
    else:
        api = HfApi()
        info = api.model_info(repo, files_metadata=True)
        revision = info.sha
        aux_info = info if aux_repo == repo else api.model_info(aux_repo, files_metadata=True)
        files = {s.rfilename: s.size for s in info.siblings}
        aux_files = {s.rfilename: s.size for s in aux_info.siblings}
        if quant in UD_QUANTS:
            core = f"{quant}/Swift-Qwen4-35B-A3B-{quant}-00001-of-00002.gguf"
            # Use the standalone table of the Swift derivative, not the bundled IQ4_NL shard.
            ple = unique(aux_files, lambda n: n.startswith(("engram/", "ngram/"))
                         and n.endswith((f"-{ple_quant}.gguf", f"-{ple_quant}.gguf_file")),
                         f"{ple_quant} PLE table")
        else:
            core = unique(files, lambda n: "/" not in n and n.endswith(
                f"-{quant.removeprefix('GSQ-RCO-')}-00001-of-00002.gguf"), "Swift GSQ first shard")
            ple = unique(aux_files, lambda n: n.startswith(("ngram/", "engram/"))
                         and n.endswith((f"-{ple_quant}.gguf", f"-{ple_quant}.gguf_file")),
                         f"{ple_quant} PLE table")
        if core not in files:
            raise RuntimeError(f"Missing Swift model file: {core}")
        projectors = [n for n in aux_files if "/" not in n and n.startswith("mmproj") and n.endswith("BF16.gguf")]
        sources = dict(identity, revision=revision, aux_revision=aux_info.sha,
                       core=core, ple=ple, projectors=projectors,
                       core_size=files[core], ple_size=aux_files[ple],
                       projector_sizes={n: aux_files[n] for n in projectors})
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

    print(f"Swift {quant} / PLE {ple_quant}: {repo}@{sources['revision']}", flush=True)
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
        projector = unique(sources["projectors"], lambda n: True, "BF16 vision projector")
        target = download(aux_repo, sources["aux_revision"], projector,
                          sources["projector_sizes"][projector])
        alias("mmproj-BF16.gguf", target)
    print(f"Swift GGUF ready: {core}; PLE: {ple}", flush=True)


if __name__ == "__main__":
    main()
