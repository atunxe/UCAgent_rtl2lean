"""Repeat a Lean verification against a recorded RTL and model contract."""

import argparse
import importlib.metadata
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tomllib

import rtl2lean
from native_release import NATIVE_VERSION, SOURCE, TOOLCHAIN, sha, validate_release

NATIVE_ROOT = Path(rtl2lean.__file__).resolve().parent
SCRIPTS = NATIVE_ROOT / "resources/skills/rtl2lean-ut/scripts"
sys.path.insert(0, str(SCRIPTS))
# Load the helpers from the selected distribution, even when a skill is assembled locally.
ck = importlib.import_module("checkpoints")
ut = importlib.import_module("ut")

VERSION = "1.5.2"
INCLUDE = re.compile(r"\x60include\b\s*(?:\"([^\"\r\n]+)\")?")


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def local_file(path):
    path = Path(path)
    if not path.is_file():
        raise ValueError(f"missing input {path}")
    return path


def version(command, cwd=None):
    result = subprocess.run(command, cwd=cwd, capture_output=True, text=True, timeout=30)
    if result.returncode:
        raise ValueError(f"cannot read version for {command[0]}: {result.stderr.strip()}")
    return result.stdout.strip()


def dep_files(sources, includes):
    """Find literal includes conservatively, even in inactive preprocessor branches."""
    result = set()
    pending = list(sources)
    while pending:
        path = pending.pop()
        if path.suffix.lower() == ".il":
            continue
        text = path.read_text(encoding="utf-8")
        # Preserve quoted strings while removing comments. Ignore directives inside strings.
        tokens = re.finditer(r'//[^\n]*|/\*[\s\S]*?\*/|\x60include\b\s*(?:"[^"\r\n]+")?|"(?:\\.|[^"\\])*"', text)
        for token in tokens:
            match = INCLUDE.fullmatch(token[0])
            if not match:
                continue
            name = match[1]
            if not name:
                raise ValueError(f"{path}: cannot lock a nonliteral Verilog include")
            files = {p.resolve() for folder in [path.parent, *includes]
                     if (p := folder / name).is_file()}
            if len(files) != 1:
                raise ValueError(f"{path}: missing or ambiguous Verilog include {name!r}")
            dep = files.pop()
            if dep not in result:
                result.add(dep)
                pending.append(dep)
    return result


def native_release(native):
    if importlib.metadata.version("rtl2lean") != NATIVE_VERSION:
        raise ValueError(f"expected rtl2lean {NATIVE_VERSION} in the selected Python environment")
    return validate_release(native.parent.parent, NATIVE_ROOT)


def check_toolchain(project, manifest):
    selected = (project / "lean-toolchain").read_text().strip()
    if selected != TOOLCHAIN or manifest["tools"]["lean"] != TOOLCHAIN:
        raise ValueError(f"model requires {selected}, expected {TOOLCHAIN}. "
                         "Use the original workflow for archived runs, or run migrate-model in a new directory.")


def model_snapshot(project, plan, native):
    manifest_path = project / "manifest.json"
    manifest = read(manifest_path)
    if manifest["version"] != 1:
        raise ValueError("unsupported generated model manifest version")
    check_toolchain(project, manifest)
    replay = manifest["rtl_replay"]
    root = Path(manifest["source_root"])
    sources = [root / p for p in replay["sources"]]
    original = {str(root / p): digest for p, digest in replay["digests"].items()}
    if not sources or not all(str(p) in original for p in sources):
        raise ValueError("model manifest has no conversion-time digest for one or more RTL inputs")
    inputs = {str(p): sha(local_file(p)) for p in map(Path, original)}
    for path, digest in original.items():
        if inputs[path] != digest:
            raise ValueError(f"RTL input changed since conversion: {path}")
    includes = [root / p for p in replay["includes"]]
    dependencies = {str(p): sha(p) for p in sorted(dep_files(sources, includes))}
    modules = manifest.get("gate_modules", [])
    if not isinstance(modules, list):
        raise ValueError("invalid gate_modules")
    unlisted = {p.stem for p in project.glob("RTL2LeanGates_*.lean")} - set(modules)
    if unlisted:
        raise ValueError(f"unlisted gate modules: {sorted(unlisted)}")
    model_files = ["manifest.json", "model.ir.json", "lean-toolchain", "lakefile.toml",
                   "Runtime.lean", "Verification.lean", manifest["model_module"] + ".lean",
                   *(n + ".lean" for n in modules)]
    if (project / "LeanGoals.lean").exists():
        model_files.append("LeanGoals.lean")
    # Lake creates this empty file on the first proof run. The generated model has no
    # external package dependencies, so creation of an empty manifest is expected.
    if tomllib.loads((project / "lakefile.toml").read_text(encoding="utf-8")).get("require"):
        raise ValueError("unexpected external dependencies in generated Lake project")
    lake_manifest = project / "lake-manifest.json"
    if lake_manifest.exists() and read(lake_manifest)["packages"]:
        raise ValueError("unexpected external dependencies in generated Lake project")
    for name in model_files:
        if Path(name).name != name:
            raise ValueError(f"invalid model filename {name!r}")
    native_dist = native.parent.parent
    release = native_release(native)
    if version([native, "--version"]) != "rtl2lean " + NATIVE_VERSION:
        raise ValueError("unexpected rtl2lean command on PATH")
    pkg_files = list(NATIVE_ROOT.rglob("*.so"))
    pkg_files.extend((NATIVE_ROOT / "_pdr").rglob("*.py"))
    pkg_files.extend(SCRIPTS / n for n in ("ut.py", "checkpoints.py"))
    # Pin the installed package files that provide the executable as well as its release metadata.
    pkg_files.extend(p for p in NATIVE_ROOT.iterdir() if p.is_file() and p.name != "py.typed")
    lake = os.environ.get("LAKE", "lake")
    yosys = os.environ.get("YOSYS", "yosys")
    lean = version([lake, "env", "lean", "--version"], cwd=project)
    if not lean.startswith("Lean (version 4.36.0,"):
        raise ValueError(f"expected Lean 4.36.0, found {lean}")
    return {
        "schema": 1,
        "workflow_version": VERSION,
        "project": str(project),
        "plan": {"path": str(plan), "sha256": sha(plan)},
        "top": manifest["top"], "clock": manifest["clock"], "timebase": manifest["timebase"],
        "source_root": str(root), "sources": list(map(str, sources)), "input_sha256": inputs,
        "defines": replay["defines"], "include_dirs": list(map(str, includes)),
        "include_sha256": dependencies, "clocks": replay["clocks"],
        "properties": [{k: p[k] for k in ("id", "kind", "label", "statement", "source")}
                       for p in manifest["properties"]],
        "model_sha256": {n: sha(local_file(project / n)) for n in model_files},
        "tools_at_conversion": manifest["tools"],
        "tools_at_lock": {
            "native": "rtl2lean " + NATIVE_VERSION,
            "native_cli_sha256": sha(native_dist / ".venv/bin/rtl2lean"),
            "native_source": release["source"],
            "native_launcher_sha256": sha(native),
            "native_start_sha256": sha(native_dist / "start.sh"),
            "release_sha256": sha(native_dist / "packages/rtl2lean-release.json"),
            "native_package_sha256": {str(p.relative_to(NATIVE_ROOT)): sha(p)
                                      for p in sorted(set(pkg_files))},
            "lean": lean,
            "yosys": version([yosys, "-V"]),
        },
    }


def require_fixed(expected, actual):
    def differences(left, right):
        return sorted((left.keys() ^ right.keys()) |
                      {k for k in left.keys() & right.keys() if left[k] != right[k]})

    changed = differences(expected, actual)
    if changed:
        details = []
        for key in changed:
            left, right = expected.get(key), actual.get(key)
            if isinstance(left, dict) and isinstance(right, dict):
                diff = differences(left, right)
                details.append(f"{key} ({', '.join(diff)})")
            else:
                details.append(key)
        raise ValueError("input lock does not match: " + ", ".join(details))


def checked_paths(args):
    return args.model.resolve(strict=True), args.plan.resolve(strict=True)


def check_snapshot(expected, actual):
    # Normalize only the schema-1 workflow tag. Native and model hashes must still match.
    if expected.get("workflow_version") in ("1.2.0", "1.3.0", "1.4.0", "1.5.0", "1.5.1") and expected.get("schema") == 1:
        expected = dict(expected, workflow_version=VERSION)
    require_fixed(expected, actual)


def workflow_result(report, outcome, code, output, detail=None):
    result = {"workflow_version": VERSION, "native_source": SOURCE, "outcome": outcome, "exit_code": code,
              "scope": "local_plan", "module_signoff": "not_evaluated",
              "native_exit_code": report["exit_code"] if report else None,
              "native_summary": report["summary"] if report else None}
    if detail:
        result["error"] = detail
    ut.write_json(output / "workflow_result.json", result)
    print(f"local plan only · {outcome} (exit {code}) · {output}", file=sys.stderr if code == 2 else sys.stdout)
    return code


def proof_inputs(project, inventory, snapshot):
    """3617499 automatically loads LeanGoals.lean from the converted model."""
    declaration = project / "LeanGoals.lean"
    expected = snapshot["model_sha256"].get(declaration.name)
    proofs = []
    for entry in inventory:
        path = Path(entry["file"])
        if path.name == declaration.name:
            if (entry["property_id"] is not None or not expected
                    or sha(path) != expected or sha(declaration) != expected):
                raise ValueError("LeanGoals.lean must be a non-proof declaration identical to the locked model")
        else:
            proofs.append(entry)
    if not proofs:
        raise ValueError("inventory has no proof files other than the goal definitions")
    return proofs, declaration if expected else None


def evidence_snapshot(path, inventory, project, snapshot):
    proofs, declaration = proof_inputs(project, inventory, snapshot)
    files = {e["file"]: sha(Path(e["file"])) for e in proofs}
    if declaration:
        files[str(declaration)] = sha(declaration)
    return {"inventory": sha(path), "proofs": files,
            "listed_inputs": {e["file"]: sha(Path(e["file"])) for e in inventory}}


def verify(args, native):
    project, plan = checked_paths(args)
    output = args.out.resolve()
    if output.is_relative_to(project):
        raise ValueError("use a result directory outside the generated Lean project")
    output.mkdir(parents=True, exist_ok=False)
    report = None
    state = "input_lock_failed"
    try:
        expected = read(args.lock)
        before = model_snapshot(project, plan, native)
        check_snapshot(expected, before)
        ut.write_json(output / "input_lock.json", before)
        state = "verification_error"
        plan_data = ck.read_plan(plan)
        with (output / "log_verify.log").open("w", encoding="utf-8") as log:
            contract = ut.inspect([str(native)], project, log, output / "result_inspect.json", args.timeout)
            state = "inventory_error"
            inventory = ut.read_inventory(args.inventory.resolve(strict=True), contract["properties"])
            if not inventory:
                raise ValueError("the Lean evidence inventory is empty")
            proof_files, _ = proof_inputs(project, inventory, before)
            evidence = evidence_snapshot(args.inventory, inventory, project, before)
            ut.write_json(output / "evidence_sha256.json", evidence)
            state = "verification_error"
            cmd = ["prove", str(project), "--summary-only", "--verbose",
                   "--json", "-", "--no-search", "--timeout", str(args.timeout)]
            if not args.use_cache:
                cmd.append("--no-cache")
            for entry in proof_files:
                cmd.extend(["--proof", entry["file"]])
            report = ut.invoke([str(native)], cmd, log, output / "result_proof.json", sys.stdout)
        state = "input_lock_failed"
        require_fixed(before, model_snapshot(project, plan, native))
        state = "evidence_changed"
        require_fixed(evidence, evidence_snapshot(args.inventory, inventory, project, before))
        state = "verification_error"
        ut.check_project(contract, report)
        from workflow_audit import audit, render, summarize
        result = audit(ck, contract, plan, plan_data, inventory, report, evidence)
        from spec_audit import echo_warnings
        result.update(scope="local_plan", module_signoff="not_evaluated",
                      review_warnings=echo_warnings(before))
        ut.write_json(output / "result_progress.json", result)
        (output / "result_map.md").write_text(render(ck, result), encoding="utf-8")
        summarize(result)
        code = result["exit_code"]
        if code == 2:
            failed = [d for d in report["proof_compilation"] if d.get("status") == "failed"]
            outcome = ("lean_compilation_failed" if failed else
                       "native_error" if report["exit_code"] == 2 else "evidence_or_mapping_audit_failed")
        else:
            outcome = {0: "verified", 1: "counterexample", 3: "open_or_bounded"}[code]
        from open_diagnostics import diagnose
        try:
            diagnose(project, output, result, report, before, args.probe_seconds,
                     args.inventory.resolve(), ut.read_inventory)
        except (OSError, ValueError, KeyError, TypeError, IndexError, subprocess.SubprocessError) as error:
            print(f"Optional diagnostics unavailable: {error}", file=sys.stderr)
            ut.write_json(output / "diagnosis.json", {"diagnostic_error": str(error)})
        return workflow_result(report, outcome, code, output)
    except (OSError, ValueError, KeyError, TypeError, subprocess.TimeoutExpired) as error:
        print(str(error), file=sys.stderr)
        return workflow_result(report, state, 2, output, str(error))


def main(native, argv=None):
    parser = argparse.ArgumentParser(prog="rtl2lean-locked", description=__doc__,
        epilog="Also: demo (full + slice), --check (dependencies), native <command>, "
               "doctor, example, verify and report (separate 1.5.2 installation).")
    try:
        native_release(native)
    except (OSError, ValueError, KeyError, TypeError, importlib.metadata.PackageNotFoundError) as error:
        parser.error(str(error))
    parser.add_argument("--version", action="version",
                        version=f"rtl2lean-workflow {VERSION} (native rtl2lean {NATIVE_VERSION}, Lean 4.36.0)")
    sub = parser.add_subparsers(dest="command", required=True)
    for name, help_text in (
        ("lock-model", "record RTL paths, conversion settings, tool versions, and Lean model hashes"),
        ("verify-locked", "check the recorded inputs, then run and audit Lean evidence"),
    ):
        p = sub.add_parser(name, help=help_text)
        p.add_argument("--model", required=True, type=Path)
        p.add_argument("--plan", required=True, type=Path)
        p.add_argument("--lock", required=True, type=Path)
        if name == "verify-locked":
            p.add_argument("--inventory", required=True, type=Path)
            p.add_argument("--out", required=True, type=Path)
            p.add_argument("--timeout", type=int, default=300, help="seconds per Lean invocation")
            p.add_argument("--use-cache", action="store_true")
            p.add_argument("--probe-seconds", type=int, default=30,
                           help="total budget for advisory OPEN queries (0 disables SAT probes)")
    p = sub.add_parser("register-bridge", help="generate and Lean-check register access lemmas")
    p.add_argument("--model", required=True, type=Path)
    p.add_argument("--signal", required=True, action="append", help="exact RTL register alias, or alias[bit]")
    p.add_argument("--out", required=True, type=Path)
    p.add_argument("--timeout", type=int, default=300)
    from migrate import add_command
    add_command(sub)
    from spec_audit import add_commands
    add_commands(sub)
    from report_html import add_arguments, run_report
    p = sub.add_parser("report-html", help="export an offline HTML report from a saved module audit")
    add_arguments(p)
    p.set_defaults(handler=run_report)
    args = parser.parse_args(argv)
    if getattr(args, "probe_seconds", 0) < 0:
        parser.error("--probe-seconds must be nonnegative")
    if getattr(args, "timeout", 1) < 1:
        parser.error("--timeout must be positive")
    try:
        if hasattr(args, "handler"):
            return args.handler(args, native)
        if args.command == "verify-locked":
            return verify(args, native)
        if args.command == "register-bridge":
            check_toolchain(args.model, read(args.model / "manifest.json"))
            from register_bridge import build
            return build(args)
        snapshot = model_snapshot(*checked_paths(args), native)
        args.lock.parent.mkdir(parents=True, exist_ok=True)
        with args.lock.open("x", encoding="utf-8") as stream:
            stream.write(ut.json_text(snapshot))
        print(f"Locked {snapshot['top']} · {len(snapshot['properties'])} properties · {args.lock}")
        return 0
    except (OSError, ValueError, KeyError, TypeError, AttributeError, IndexError, EOFError, subprocess.TimeoutExpired) as error:
        print(f"{args.command}: {error}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.modules["locked_verify"] = sys.modules[__name__]
    sys.exit(main(Path(sys.argv.pop(1)).resolve(strict=True)))
