"""Rebuild archived RTL with 3617499, preserving original scope and evidence paths."""

import shutil
import subprocess
from argparse import Namespace
from pathlib import Path

import locked_verify as lv
import spec_audit as spec

CONTRACT = (
    "top",
    "clock",
    "timebase",
    "plan",
    "source_root",
    "sources",
    "input_sha256",
    "defines",
    "include_dirs",
    "include_sha256",
    "clocks",
    "properties",
)
ARCHIVED = {"4b138ea04918f0b3741b63cc1b4ff2f4e0cc6e40", "de21997490db07cf602c549956e6eab88552fab8", lv.SOURCE}


def add_command(sub):
    for name, handler, note in [
        ("migrate-model", one, "reconvert an archived model lock, optionally verify an inventory"),
        ("migrate-spec", module, "rebuild an archived spec lock and its batches, optionally run verify-spec"),
    ]:
        p = sub.add_parser(name, help=note)
        p.add_argument("--lock", type=Path, required=True, help="existing lock, read only")
        p.add_argument("--out", type=Path, required=True, help="new output directory outside archived models")
        p.add_argument("--timeout", type=int, default=300)
        if name == "migrate-model":
            p.add_argument("--inventory", type=Path, help="also run verify-locked with this inventory")
        else:
            p.add_argument(
                "--verify", action="store_true", help="run verify-spec after migrating all batches"
            )
        p.set_defaults(handler=handler)


def validate(old):
    if (
        old.get("schema") != 1
        or old["workflow_version"] not in ("1.2.0", "1.3.0", "1.4.0", "1.5.0", "1.5.1", lv.VERSION)
        or old["tools_at_lock"]["native_source"] not in ARCHIVED
    ):
        raise ValueError("unknown model lock version or engine")
    model = Path(old["project"])
    if not model.is_absolute() or not old["sources"]:
        raise ValueError("missing original project or RTL paths")
    if not {"model.ir.json", "manifest.json"} <= old["model_sha256"].keys():
        raise ValueError("missing archived IR or manifest digest")
    if (model / "LeanGoals.lean").exists() != ("LeanGoals.lean" in old["model_sha256"]):
        raise ValueError("archived LeanGoals.lean was added or removed")
    files = {old["plan"]["path"]: old["plan"]["sha256"], **old["input_sha256"], **old["include_sha256"]}
    for name, expected in old["model_sha256"].items():
        if Path(name).name != name:
            raise ValueError("invalid locked model filename")
        files[str(model / name)] = expected
    if not set(old["sources"]) <= old["input_sha256"].keys():
        raise ValueError("source missing from original lock")
    for path, expected in files.items():
        if not Path(path).is_absolute() or lv.sha(lv.local_file(path)) != expected:
            raise ValueError(f"archived input changed: {path}")
    return model


def check_ir(before, after):
    # 3617499 adds a word-level representation. Keep the full new IR in the lock.
    # All old fields, including register numbering, must remain identical.
    if "word_ir" not in before and "word_ir" in after:
        after = {k: v for k, v in after.items() if k != "word_ir"}
    lv.require_fixed(before, after)


def rebuild(lock, dest, native, timeout):
    digest = lv.sha(lock)
    old = lv.read(lock)
    prev = validate(old)
    if dest.is_relative_to(prev.resolve()):
        raise ValueError("choose a directory outside the archived model")
    dest.mkdir(parents=True, exist_ok=False)
    project, plan = dest / "model", Path(old["plan"]["path"])
    cmd = [
        str(native),
        "convert",
        "--top",
        old["top"],
        "--out",
        str(project),
        "--expect-properties",
        str(len(old["properties"])),
    ]
    if old["clock"]:
        cmd.extend(["--clock", old["clock"]])
    for flag, values in [("-I", old["include_dirs"]), ("-D", old["defines"])]:
        for value in values:
            cmd.extend([flag, value])
    cmd.extend(["--", *old["sources"]])
    lv.ut.write_json(dest / "conversion.json", {"cwd": old["source_root"], "argv": cmd})
    with (dest / "convert.log").open("x") as log:
        rc = subprocess.run(
            cmd, cwd=old["source_root"], stdout=log, stderr=subprocess.STDOUT, timeout=timeout, check=False
        ).returncode
    if rc:
        raise ValueError(f"conversion failed, see {dest / 'convert.log'}")
    check_ir(lv.read(prev / "model.ir.json"), lv.read(project / "model.ir.json"))
    if "LeanGoals.lean" in old["model_sha256"]:
        target = project / "LeanGoals.lean"
        if target.exists():
            raise ValueError("new conversion already created custom goals")
        shutil.copyfile(prev / target.name, target)
        if lv.sha(target) != old["model_sha256"][target.name]:
            raise ValueError("custom goal file changed")
    current = lv.model_snapshot(project, plan, native)
    lv.require_fixed({k: old[k] for k in CONTRACT}, {k: current[k] for k in CONTRACT})
    validate(old)
    if lv.sha(lock) != digest:
        raise ValueError("archived lock changed while rebuilding")
    new_lock = dest / "model.lock.json"
    with new_lock.open("x") as f:
        f.write(lv.ut.json_text(current))
    lv.ut.write_json(
        dest / "migration.json",
        {
            "old_lock": str(lock),
            "old_sha256": digest,
            "old_source": old["tools_at_lock"]["native_source"],
            "new_source": lv.SOURCE,
            "original_contract_matched": True,
            "original_ir_fields_matched": True,
            "custom_goals_copied": "LeanGoals.lean" in old["model_sha256"],
            "new_lock": str(new_lock),
            "new_sha256": lv.sha(new_lock),
            "proof_status": "see separate verification results",
        },
    )
    print(f"Rebuilt {current['top']} · {new_lock}", flush=True)
    return new_lock, project, plan


def one(args, native):
    dest = args.out.resolve()
    lock, project, plan = rebuild(args.lock.resolve(strict=True), dest, native, args.timeout)
    if not args.inventory:
        return 0
    return lv.verify(
        Namespace(
            model=project,
            plan=plan,
            lock=lock,
            inventory=args.inventory,
            out=dest / "results",
            timeout=args.timeout,
            probe_seconds=30,
            use_cache=False,
        ),
        native,
    )


def module(args, native):
    src, dest = args.lock.resolve(strict=True), args.out.resolve()
    digest = lv.sha(src)
    old = lv.read(src)
    cfg = Path(old["config"]).resolve(strict=True)
    spec.check_spec_lock(old, spec.snapshot(cfg))
    conf = lv.read(cfg)
    for b in old["batches"].values():
        if dest.is_relative_to(Path(b["model"]).resolve()):
            raise ValueError("choose a directory outside all archived models")
        validate(lv.read(Path(b["lock"])))
    dest.mkdir(parents=True, exist_ok=False)
    for k in ("spec", "filelist"):
        conf[k] = str((cfg.parent / conf[k]).resolve(strict=True))
    for sim in conf.get("simulations", []):
        if "ports" in sim:
            sim["ports"] = str((cfg.parent / sim["ports"]).resolve(strict=True))
        sim["traces"] = [str((cfg.parent / t).resolve(strict=True)) for t in sim["traces"]]
    for batch in conf["batches"]:
        name = batch["name"]
        info = old["batches"][name]
        lock, _, _ = rebuild(Path(info["lock"]), dest / "batches" / name, native, args.timeout)
        batch.update(lock=str(lock), inventory=info["inventory"])
    target = dest / "module.json"
    lv.ut.write_json(target, conf)
    snapshot = spec.snapshot(target)
    spec.check_spec_lock(old, spec.snapshot(cfg))
    if lv.sha(src) != digest:
        raise ValueError("archived specification lock changed")
    for field in ["top", "spec", "rows", "blockers", "clock_check", "simulations"]:
        if old[field] != snapshot[field]:
            raise ValueError(f"changed specification field: {field}")
    if old["batches"].keys() != snapshot["batches"].keys():
        raise ValueError("changed batch list")
    for name, batch in old["batches"].items():
        for k in ["scope", "links", "plan", "inventory"]:
            if batch[k] != snapshot["batches"][name][k]:
                raise ValueError(f"changed {name} {k}")
    new_lock = dest / "spec.lock.json"
    with new_lock.open("x") as f:
        f.write(lv.ut.json_text(snapshot))
    lv.ut.write_json(
        dest / "migration.json",
        {
            "old_lock": str(src),
            "old_sha256": digest,
            "new_lock": str(new_lock),
            "new_sha256": lv.sha(new_lock),
            "workflow_version": lv.VERSION,
            "batches": list(snapshot["batches"]),
            "proof_status": "see separate verification results",
        },
    )
    print(f"Rebuilt {old['top']} · {new_lock}", flush=True)
    if args.verify:
        return spec.verify(Namespace(lock=new_lock, out=dest / "audit", timeout=args.timeout), native)
    return 0
