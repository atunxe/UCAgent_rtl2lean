"""Repeat a Lean verification against a recorded RTL and model contract."""

import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tomllib

import rtl2lean

NATIVE_ROOT = Path(rtl2lean.__file__).resolve().parent
SCRIPTS = NATIVE_ROOT / "resources/skills/rtl2lean-ut/scripts"
sys.path.insert(0, str(SCRIPTS))
import checkpoints as ck
import ut

VERSION = "1.5.1"
NATIVE_BUILDS = {
    "4b138ea04918f0b3741b63cc1b4ff2f4e0cc6e40": "47d072a7e943893b95ce2c41f6e958b58767b3ec873200e9e73cb550404b4324",
    "de21997490db07cf602c549956e6eab88552fab8": "6e600650370976a19e034a9ec2c1a5f818e2c643d85bd57df17ea9e5a483c1c2",
}
INCLUDE = re.compile(r"\x60include\b\s*(?:\"([^\"\r\n]+)\")?")


def sha(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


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
    release = read(native.parent.parent / "packages/rtl2lean-release.json")
    expected = NATIVE_BUILDS.get(release["source"])
    if release.get("version") != "0.1.0" or not expected:
        raise ValueError("unexpected rtl2lean native release")
    if sha(NATIVE_ROOT / "_native.abi3.so") != expected:
        raise ValueError("native extension does not match the release")
    return release


def model_snapshot(project, plan, native):
    manifest_path = project / "manifest.json"
    manifest = read(manifest_path)
    if manifest["version"] != 1:
        raise ValueError("unsupported generated model manifest version")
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
    pkg_files = list(NATIVE_ROOT.rglob("*.so"))
    pkg_files.extend(SCRIPTS / n for n in ("ut.py", "checkpoints.py"))
    # Pin the installed package files that provide the executable as well as its release metadata.
    pkg_files.extend(p for p in NATIVE_ROOT.iterdir() if p.is_file() and p.name != "py.typed")
    lake = os.environ.get("LAKE", "lake")
    yosys = os.environ.get("YOSYS", "yosys")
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
            "native": version([native, "--version"]),
            "native_source": release["source"],
            "native_launcher_sha256": sha(native),
            "native_start_sha256": sha(native_dist / "start.sh"),
            "release_sha256": sha(native_dist / "packages/rtl2lean-release.json"),
            "native_package_sha256": {str(p.relative_to(NATIVE_ROOT)): sha(p)
                                      for p in sorted(set(pkg_files))},
            "lean": version([lake, "env", "lean", "--version"], cwd=project),
            "yosys": version([yosys, "-V"]),
        },
    }


def require_fixed(expected, actual):
    changed = [k for k in sorted(expected.keys() | actual.keys()) if expected.get(k) != actual.get(k)]
    if changed:
        details = []
        for key in changed:
            left, right = expected.get(key), actual.get(key)
            if isinstance(left, dict) and isinstance(right, dict):
                diff = [x for x in sorted(left.keys() | right.keys()) if left.get(x) != right.get(x)]
                details.append(f"{key} ({', '.join(diff)})")
            else:
                details.append(key)
        raise ValueError("input lock does not match: " + ", ".join(details))


def checked_paths(args):
    return args.model.resolve(strict=True), args.plan.resolve(strict=True)


def check_snapshot(expected, actual):
    # Previous schema-1 locks differ only in the workflow version.
    if expected.get("workflow_version") in ("1.2.0", "1.3.0", "1.4.0", "1.5.0") and expected.get("schema") == 1:
        expected = dict(expected, workflow_version=VERSION)
    require_fixed(expected, actual)


def workflow_result(report, outcome, code, output, detail=None):
    result = {"workflow_version": VERSION, "outcome": outcome, "exit_code": code,
              "scope": "local_plan", "module_signoff": "not_evaluated",
              "native_exit_code": report["exit_code"] if report else None,
              "native_summary": report["summary"] if report else None}
    if detail:
        result["error"] = detail
    ut.write_json(output / "workflow_result.json", result)
    print(f"local plan only · {outcome} (exit {code}) · {output}", file=sys.stderr if code == 2 else sys.stdout)
    return code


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
            evidence = {"inventory": sha(args.inventory),
                        "proofs": {e["file"]: sha(Path(e["file"])) for e in inventory}}
            ut.write_json(output / "evidence_sha256.json", evidence)
            state = "verification_error"
            cmd = ["prove", str(project), "--summary-only", "--verbose",
                   "--json", "-", "--no-search", "--timeout", str(args.timeout)]
            if not args.use_cache:
                cmd.append("--no-cache")
            for entry in inventory:
                cmd.extend(["--proof", entry["file"]])
            report = ut.invoke([str(native)], cmd, log, output / "result_proof.json", sys.stdout)
        state = "input_lock_failed"
        require_fixed(before, model_snapshot(project, plan, native))
        state = "evidence_changed"
        require_fixed(evidence, {"inventory": sha(args.inventory),
                                 "proofs": {e["file"]: sha(Path(e["file"])) for e in inventory}})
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
    parser = argparse.ArgumentParser(description=__doc__, epilog="Other commands: native (pinned rtl2lean); example, doctor, verify, report (legacy workflow).")
    try:
        build = native_release(native)["source"][:7]
    except (OSError, KeyError, ValueError) as error:
        parser.error(str(error))
    parser.add_argument("--version", action="version",
                        version=f"rtl2lean-workflow {VERSION} (native rtl2lean 0.1.0+{build})")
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
