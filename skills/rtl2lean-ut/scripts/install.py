"""Assemble a local rtl2lean-ut skill with resources from the pinned native installation."""

import argparse
import json
import os
from pathlib import Path
import shutil
import tempfile

SOURCE = Path(__file__).resolve().parents[1]
REVISION = "4b138ea04918f0b3741b63cc1b4ff2f4e0cc6e40"
DEFAULT_ROOT = Path.home() / "rtl2lean-20261217-4b138ea"


def assemble(root: Path, parent: Path) -> Path:
    target = parent / SOURCE.name
    if target.exists() or target.is_symlink():
        raise FileExistsError(f"Destination already exists: {target}")
    if SOURCE in target.parents:
        raise ValueError("Choose a destination outside the source skill directory")
    release = root / "packages/rtl2lean-release.json"
    if json.loads(release.read_text(encoding="utf-8")).get("source") != REVISION:
        raise ValueError(f"Expected rtl2lean native revision {REVISION}")
    candidates = list((root / ".venv/lib").glob("python*/site-packages/rtl2lean/resources"))
    if len(candidates) != 1:
        raise ValueError(f"Expected one installed rtl2lean resource directory under {root}")
    resources = candidates[0]
    native = resources / "skills/rtl2lean-ut"
    parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=parent, prefix=".rtl2lean-ut-") as tmp:
        dest = Path(tmp) / SOURCE.name
        for name in ("agents", "assets", "references", "scripts"):
            shutil.copytree(SOURCE / name, dest / name,
                            ignore=shutil.ignore_patterns("__pycache__", "*.pyc", "install.py"))
        shutil.copyfile(SOURCE / "SKILL.md", dest / "SKILL.md")
        for name in ("ut.py", "checkpoints.py", "final_report.py"):
            shutil.copy(native / "scripts" / name, dest / "scripts" / name)
        for name in ("code-coverage", "evidence", "final-report", "first-verification",
                     "functional-plan", "layout", "read-only-rtl", "rtl-patterns", "simulator-replay"):
            ref = name + ".md"
            text = (native / "references" / ref).read_text(encoding="utf-8")
            text = text.replace("../../../examples/", "../assets/")
            text = text.replace("-f examples/handshake/config_sources.txt",
                                '-f "$SKILL/assets/handshake/config_sources.txt"')
            (dest / "references" / ref).write_text(text, encoding="utf-8")
        guide = (native / "SKILL.md").read_text(encoding="utf-8")
        body = guide.split("\n---\n", 1)[1] if guide.startswith("---\n") else guide
        (dest / "references/native-ut.md").write_text(
            body.replace("](references/", "](").replace("](assets/", "](../assets/"), encoding="utf-8")
        shutil.copyfile(native / "assets/report_template.html", dest / "assets/report_template.html")
        for name in ("increment", "fifo", "handshake"):
            base = native / "assets" if name == "increment" else resources / "examples"
            paths = (["config_sources.txt", "plan_functions.md", "config_evidence.json",
                      "rtl/ut_increment.sv", "checks/top_ut_increment.sv", "analysis/analysis_bug.json",
                      "evidence/proof_max_input_seen.lean", "evidence/proof_wraps_at_max.lean"]
                     if name == "increment" else
                     ["config_sources.txt", f"rtl/{name}.sv", f"checks/top_{name}.sv"])
            for item in paths:
                out = dest / "assets" / name / item
                out.parent.mkdir(exist_ok=True, parents=True)
                shutil.copyfile(base / name / item, out)
        for exe in ("scripts/rtl2lean-locked", "assets/mask/run.sh"):
            (dest / exe).chmod(0o755)
        dest.rename(target)
    return target


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("parent", type=Path, help="Skills directory in which to create rtl2lean-ut")
    parser.add_argument("--native-root", type=Path,
                        default=Path(os.environ.get("RTL2LEAN_NATIVE_ROOT", DEFAULT_ROOT)))
    args = parser.parse_args()
    try:
        print(assemble(args.native_root.expanduser().resolve(), args.parent.expanduser().resolve()))
    except (OSError, ValueError) as exc:
        parser.exit(2, f"Cannot assemble rtl2lean-ut: {exc}\n")
