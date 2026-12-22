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
    parser.add_argument("--example", action="store_true",
                        help="use the self-contained examples/<module> package")
    args = parser.parse_args()
    if args.example:
        if not args.module.isidentifier():
            parser.error("invalid module name")
        archive = ROOT / "examples" / args.module
        groups = read(archive / "bundle.json")["groups"]
        reports = archive / "reports"
    else:
        archive = ARCHIVE
        groups = read(archive / "bundle.json")["modules"][args.module]["batches"]
        reports = archive / "reports" / args.module
    if args.batch not in groups:
        parser.error("choose a check group from " + ", ".join(groups))
    meta = groups[args.batch]
    expected = read(archive / meta["result"])
    evidence = archive / meta["evidence"]
    proofs = {p.name: p for folder in ("helpers", "proofs")
              for p in (evidence / folder).glob("*.lean")}
    inventory = read(evidence / "inventory.json")
    with tempfile.TemporaryDirectory(prefix="mmu-recheck-") as tmp:
        work = Path(tmp)
        model = work / "model"
        model.mkdir()
        for path in (archive / meta["model"]).iterdir():
            if path.is_file():
                shutil.copyfile(path, model / path.name)
        source_index = read(reports / "path_index.json")
        for key, rel in source_index.items():
            if not rel.startswith("sources/"):
                continue
            target = (work / key.removeprefix("@PROJECTS@/")).resolve()
            if not target.is_relative_to(work):
                raise ValueError("Source path escapes the temporary directory")
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(archive / rel, target)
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
