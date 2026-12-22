"""Recheck one archived native batch in an isolated working directory."""
import argparse
import json
import shutil
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent
ARCHIVE = ROOT / "mmu-proof.rtl2lean"


def read(path):
    return json.loads(path.read_bytes())


def signature(result):
    return sorted((p["id"], p["kind"], p["status"]) for p in result["properties"])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("module")
    parser.add_argument("batch")
    parser.add_argument("--workflow", type=Path, default=ROOT / "workflow/rtl2lean-locked")
    args = parser.parse_args()
    meta = read(ARCHIVE / "bundle.json")["modules"][args.module]["batches"][args.batch]
    expected = read(ARCHIVE / meta["result"])
    proofs = {p.name: p for p in (ARCHIVE / meta["evidence"]).rglob("*.lean")}
    inventory = read(ARCHIVE / meta["evidence"] / "inventory.json")
    with tempfile.TemporaryDirectory(prefix="mmu-recheck-") as tmp:
        work = Path(tmp)
        model = work / "model"
        shutil.copytree(ARCHIVE / meta["model"], model)
        source_index = read(ARCHIVE / "reports" / args.module / "path_index.json")
        for key, rel in source_index.items():
            if not rel.startswith("sources/"):
                continue
            target = (work / key.removeprefix("@PROJECTS@/")).resolve()
            if not target.is_relative_to(work):
                raise ValueError("Source path escapes the temporary directory")
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ARCHIVE / rel, target)
        for path in model.glob("*.json"):
            path.write_bytes(path.read_bytes().replace(b"@PROJECTS@", str(work).encode()))
        cmd = [str(args.workflow.resolve()), "native", "prove", str(model), "--summary-only",
               "--json", "-", "--no-search", "--no-cache", "--timeout", "1200"]
        for entry in inventory:
            filename = Path(entry["file"]).name
            source = model / filename if filename == "LeanGoals.lean" else proofs[filename]
            cmd += ["--proof", str(source)]
        run = subprocess.run(cmd, cwd=work, stdout=subprocess.PIPE)
        if run.returncode not in (0, 1, 3):
            raise SystemExit(f"Prover failed ({run.returncode}): {run.stdout[-1200:]!r}")
        actual = json.loads(run.stdout)
        if (actual["summary"] != expected["summary"] or signature(actual) != signature(expected)
                or run.returncode != expected["exit_code"]):
            raise SystemExit(f"Different native outcome: {actual['summary']}")
        print(args.module, args.batch, "matches archived properties", actual["summary"])


if __name__ == "__main__":
    main()
