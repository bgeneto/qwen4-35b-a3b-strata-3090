"""Prepare the Swift IQ3_S GGUF layout without modifying the Unsloth data."""
import json
import os
from pathlib import Path

from huggingface_hub import HfApi, hf_hub_download

ROOT = Path("/data/swift/checkpoint")
REPO = "ukisai/Swift-Qwen4-35B-A3B-GSQ-RCO-GGUF"
SUFFIX = "-IQ3_S-00001-of-00002.gguf"


def unique(files, predicate, description):
    matches = [name for name in files if predicate(name)]
    if len(matches) != 1:
        raise RuntimeError(f"Expected exactly one {description}; found {matches}")
    return matches[0]


def gguf_ok(path):
    try:
        with path.open("rb") as handle:
            return handle.read(4) == b"GGUF" and path.stat().st_size > 1024
    except OSError:
        return False


def main():
    ROOT.mkdir(parents=True, exist_ok=True)
    manifest = ROOT / "sources.json"
    vision = os.environ.get("VISION", "off").lower() not in ("off", "0", "false", "no")
    aux_repo = os.environ.get("STRATA_SWIFT_AUX_REPO") or REPO
    if manifest.exists():
        sources = json.loads(manifest.read_text())
        if sources["aux_repo"] != aux_repo:
            raise RuntimeError("Auxiliary repo changed: use a fresh Swift data directory to avoid stale packs")
    else:
        api = HfApi()
        revision = api.model_info(REPO).sha
        files = api.list_repo_files(REPO, revision=revision)
        core = unique(files, lambda n: "/" not in n and n.endswith(SUFFIX), "Swift IQ3_S first shard")
        aux_revision = revision if aux_repo == REPO else api.model_info(aux_repo).sha
        aux_files = files if aux_repo == REPO else api.list_repo_files(aux_repo, revision=aux_revision)
        ple = unique(aux_files, lambda n: n.startswith("ngram/") and n.endswith(("BF16.gguf", "BF16.gguf_file")), "BF16 PLE table")
        projectors = [n for n in aux_files if "/" not in n and n.startswith("mmproj") and n.endswith("BF16.gguf")]
        sources = dict(revision=revision, core=core, aux_repo=aux_repo,
                       aux_revision=aux_revision, ple=ple, projectors=projectors)
        # Persist the resolved revisions before downloading; restarts resume the same snapshot.
        tmp = manifest.with_suffix(".tmp")
        tmp.write_text(json.dumps(sources, indent=2) + "\n")
        tmp.replace(manifest)

    def download(repo, revision, name):
        path = ROOT / name
        if not gguf_ok(path):
            path = Path(hf_hub_download(repo, filename=name, revision=revision, local_dir=ROOT))
        if not gguf_ok(path):
            raise RuntimeError(f"Invalid GGUF: {path}")
        return path

    print(f"Swift checkpoint: {REPO}@{sources['revision']}", flush=True)
    core = download(REPO, sources["revision"], sources["core"])
    ple = download(sources["aux_repo"], sources["aux_revision"], sources["ple"])
    # Control resolves the selected catalog quant by its original ISTA filenames,
    # even with a custom model directory. Keep the downloaded Swift files intact
    # and expose the expected names as relative symlinks.
    def alias(name, target):
        link = ROOT / name
        if link == target:
            return
        if not link.exists() and not link.is_symlink():
            link.symlink_to(target.relative_to(ROOT))
        if link.resolve() != target.resolve() or not gguf_ok(link):
            raise RuntimeError(f"Conflicting or invalid checkpoint alias: {link}")
        print(f"Checkpoint alias: {link.name} -> {target.relative_to(ROOT)}", flush=True)

    stem = "Qwen4-35B-A3B-GSQ-RCO-IQ3_S"
    alias(stem + "-00001-of-00002.gguf", core)
    alias(stem + "-00002-of-00002.gguf", ple)
    alias(core.name.replace("-00001-of-00002.gguf", "-00002-of-00002.gguf"), ple)
    if vision:
        projector = unique(sources["projectors"], lambda n: True, "BF16 vision projector")
        download(sources["aux_repo"], sources["aux_revision"], projector)
    print(f"Swift GGUF ready: {core}", flush=True)


if __name__ == "__main__":
    main()
