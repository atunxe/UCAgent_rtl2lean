"""Bind fresh native evidence to a frozen original CK inventory."""
import argparse
from collections import Counter
from pathlib import Path
import re
import subprocess
import sys

import locked_verify as lv

CK = re.compile(r"CK-[A-Za-z0-9_-]+")
IDENT = re.compile(r"[A-Za-z_][A-Za-z0-9_]*")


def add_commands(sub):
    for name, handler, help_text in (
        ("lock-spec", lock, "freeze original spec, RTL, scope and batch mappings"),
        ("verify-spec", verify, "rerun locked batches and audit specification coverage"),
        ("clock-preflight", clocks, "inspect Yosys clock domains before single-clock conversion"),
        ("check-trace", trace, "check sparse two-beat MMU simulation traces")):
        p = sub.add_parser(name, help=help_text)
        p.set_defaults(handler=handler)
        if name != "lock-spec":
            p.add_argument("--out", required=True, type=Path)
        if name in ("verify-spec", "lock-spec"):
            p.add_argument("--lock", required=True, type=Path)
            if name == "lock-spec":
                p.add_argument("--config", required=True, type=Path)
            else:
                p.add_argument("--timeout", type=int, default=300)
        elif name == "clock-preflight":
            p.add_argument("--top", required=True)
            p.add_argument("--clock", required=True)
            p.add_argument("--filelist", type=Path, required=True)
            p.add_argument("-D", dest="defines", action="append", default=[])
            p.add_argument("--timeout", type=int, default=180)
        else:
            p.add_argument("--trace", action="append", required=True, type=Path)
            p.add_argument("--ports", required=True, type=Path)
            p.add_argument("--require-pair", action="store_true")


def clocks(args, native):
    from mmu_checks import preflight
    return preflight(args)


def trace(args, native):
    from mmu_checks import check_traces
    return check_traces(args)


def echo_warnings(model):
    # Token similarity is a review signal only. It cannot establish equivalence.
    def tokens(expr):
        expr = re.sub(r"\b\d+'[hd]([0-9]+)\b", r"\1", expr)
        return re.findall(r"\w+|==|!=|&&|\|\||[^\s()]", expr)

    warnings = []
    for source in model["sources"]:
        if Path(source).suffix not in (".sv", ".v"):
            continue
        text = Path(source).read_text(encoding="utf-8")
        if "assert" not in text:
            continue
        text = re.sub(r"//[^\n]*|/\*[\s\S]*?\*/", lambda m: "\n"*m[0].count("\n"), text)
        assignments = {}
        for m in re.finditer(r"\b(?:assign|wire|logic)\s+(?:\[[^]]+\]\s*)?(\w+)\s*=\s*([^;]+);", text):
            assignments[m[1]] = tokens(m[2])
        for m in re.finditer(r"\bassert\s*\(\s*(\w+)\s*==\s*([^;]+)\)\s*;", text):
            if assignments.get(m[1]) == tokens(m[2]):
                warnings.append(f"{source}:{text.count(chr(10), 0, m.start())+1} · {m[1]} "
                                "断言与赋值结构相似，需独立参考或时序对照")
    return warnings


def parse_spec(path):
    text = path.read_text(encoding="utf-8")
    rows = {}
    for line, raw in enumerate(text.splitlines(), 1):
        cols = [v.strip() for v in raw.strip().strip("|").split("|")]
        cols[:2] = [v.strip(chr(96)) for v in cols[:2]]
        if len(cols) < 3 or not CK.fullmatch(cols[0]):
            continue
        key, kind, requirement = cols[:3]
        if kind.lower() not in ("assume", "cover", "assert", "seq", "live"):
            continue
        if key in rows or not requirement:
            raise ValueError(f"ambiguous specification at line {line}: {key}")
        rows[key] = dict(kind=kind.lower(), requirement=requirement, line=line)
    missing = set(CK.findall(text)) - rows.keys()
    if missing or not rows:
        raise ValueError(f"need unique CK/type/requirement rows, unmatched CK: {sorted(missing)}")
    return rows


def sources(filelist):
    paths = []
    for raw in filelist.read_text(encoding="utf-8").splitlines():
        name = raw.strip()
        if not name or name.startswith(("#", "//")):
            continue
        if name.startswith(("-", "+")):
            raise ValueError(f"need a flat RTL filelist, unsupported entry {name}")
        paths.append((filelist.parent / name).resolve(strict=True))
    if not paths or len(set(paths)) != len(paths):
        raise ValueError("empty or duplicate RTL list")
    return paths


def snapshot(config):
    config = config.resolve(strict=True)
    cfg = lv.read(config)

    def resolve(name):
        return (config.parent / name).resolve(strict=True)

    spec, filelist = resolve(cfg["spec"]), resolve(cfg["filelist"])
    rtl = sources(filelist)
    rows = parse_spec(spec)
    owners = cfg.get("owners", {})
    if not isinstance(owners, dict) or set(owners) - rows.keys():
        raise ValueError("unknown CK owner mapping")
    for key, row in rows.items():
        owner = owners.get(key, "review" if row["kind"] == "assume" else "dut")
        if owner not in ("dut", "review", "environment") or (
                owner == "environment" and row["kind"] != "assume"):
            raise ValueError(f"invalid owner for {key}")
        row["owner"] = owner
    if not IDENT.fullmatch(cfg["top"]):
        raise ValueError("invalid top")
    paths = {config, spec, filelist, *rtl, *lv.dep_files(rtl, [])}
    batches = {}
    seen = set()
    for item in cfg["batches"]:
        name = item["name"]
        if not re.fullmatch(r"[a-zA-Z0-9_-]+", name) or name in batches or name == "clock_check":
            raise ValueError(f"duplicate or invalid batch: {name}")
        lockfile, inv = resolve(item["lock"]), resolve(item["inventory"])
        model = lv.read(lockfile)
        project = model["project"]
        if project in seen:
            raise ValueError(f"duplicate model: {project}")
        seen.add(project)
        plan = Path(model["plan"]["path"])
        local = list(lv.ck.read_plan(plan))
        mapping = item.get("map", {})
        if set(mapping) - set(local):
            raise ValueError(f"{name}: unknown local path")
        links = {k: mapping.get(k, k.split("/")[-1]) for k in local}
        if any(v not in rows for v in links.values()):
            raise ValueError(f"{name}: map every local path to an original CK")
        scope = item["scope"]
        if scope not in ("slice", "cone", "full"):
            raise ValueError(f"{name}: scope must be slice, cone or full")
        if scope == "full":
            if (model["top"] != cfg["top"] or
                    [str(p) for p in rtl] != model["sources"] or
                    model["defines"] != cfg["defines"] or model["clock"] != cfg["clock"] or
                    any(k.split("/")[-1] != v for k, v in links.items())):
                raise ValueError(f"{name}: full scope requires original top, ordered RTL, defines, clock and CKs")
        paths.update((lockfile, inv, plan))
        paths.update(Path(project) / f for f in model["model_sha256"])
        paths.update(Path(f) for f in model["input_sha256"])
        paths.update(Path(f) for f in model["include_sha256"])
        for entry in lv.read(inv):
            paths.add((inv.parent / entry["file"]).resolve(strict=True))
        batches[name] = dict(lock=str(lockfile), inventory=str(inv), plan=str(plan),
                             model=project, scope=scope, links=links)
    issues = cfg.get("blockers", {})
    if not isinstance(issues, dict) or any(k not in rows or not isinstance(v, str) or not v.strip()
                                           for k, v in issues.items()):
        raise ValueError("invalid blockers")
    simulations = []
    for test in cfg.get("simulations", []):
        kind = test["profile"]
        traces = [resolve(p) for p in test["traces"]]
        if not traces or kind not in ("l2tlb", "wrapper_a") or (kind == "wrapper_a" and len(traces) != 1):
            raise ValueError("bad simulation profile or traces")
        paths.update(traces)
        sim = dict(profile=kind, traces=list(map(str, traces)))
        if kind == "l2tlb":
            ports = resolve(test["ports"])
            paths.add(ports)
            sim["ports"] = str(ports)
        simulations.append(sim)
    clock_check = None
    if cfg.get("clock"):
        clock_check = dict(filelist=str(filelist), clock=cfg["clock"], defines=cfg.get("defines", []))
    return dict(schema=1, workflow_version=lv.VERSION, config=str(config), spec=str(spec),
                clock_check=clock_check,
                simulations=simulations,
                top=cfg["top"], rows=rows, batches=batches, blockers=issues,
                hashes={str(p): lv.sha(p) for p in sorted(paths)})


def lock(args, native):
    data = snapshot(args.config)
    args.lock.parent.mkdir(parents=True, exist_ok=True)
    with args.lock.open("x", encoding="utf-8") as f:
        f.write(lv.ut.json_text(data))
    print(f"Locked {len(data['rows'])} original CK · {len(data['batches'])} batches · {args.lock}")
    return 0


def evaluate(data, results, simulations=(), clock_check=None):
    rows = {key: dict(row, evidence=[], blocker=data["blockers"].get(key))
            for key, row in data["rows"].items()}
    totals = Counter()
    batches = {}
    errors, failures, review = [], [], []
    full = False
    for name, info in data["batches"].items():
        outcome, progress = results[name]
        code = outcome["exit_code"]
        summary = outcome.get("native_summary") or {}
        warnings = progress.get("review_warnings", [])
        batches[name] = dict(scope=info["scope"], outcome=outcome["outcome"], exit_code=code,
                             warnings=warnings, error=outcome.get("error"))
        if code == 2:
            errors.append(name)
            continue
        totals.update(summary)
        if code == 1 or summary.get("counterexample"):
            failures.append(name)
        if code == 3:
            review.append(name)
        # No union of separate models can stand in for a complete system model.
        complete = (info["scope"] == "full" and not warnings and code == 0
                    and all(e["checkpoint"] in info["links"] for e in progress.get("environment", []))
                    and set(info["links"].values()) == set(rows))
        seen = set()
        for ck in progress["checkpoints"]:
            key = info["links"][ck["path"]]
            row = rows[key]
            seen.add(key)
            props = ck["properties"]
            statuses = [p["status"] for p in props]
            row["evidence"].append(dict(batch=name, path=ck["path"], status=ck["status"],
                                        properties=[dict(id=p["id"], status=p["status"], kind=p["kind"])
                                                    for p in props]))
            if "counterexample" in statuses or ck["status"] == "counterexample":
                row["counterexample"] = True
                if name not in failures:
                    failures.append(name)
            if row["owner"] == "environment":
                compatible = ck["status"] == "environment" and set(statuses) == {"assumption"}
            elif row["owner"] == "dut":
                expected = "covered" if row["kind"] == "cover" else "proven"
                kinds = {"cover"} if expected == "covered" else (
                    {"live", "custom"} if row["kind"] == "live" else {"assert", "custom"})
                compatible = (ck["status"] == "resolved" and set(statuses) == {expected}
                              and all(p["kind"] in kinds for p in props))
            else:
                compatible = False
            complete &= compatible
        full |= complete and seen == set(rows)
    for row in rows.values():
        row["status"] = ("counterexample" if row.get("counterexample") else
                         "conflict" if row["blocker"] else
                         "owner_review" if row["owner"] == "review" else
                         "environment" if row["owner"] == "environment" else
                         "missing" if not row["evidence"] else
                         "review_required" if full else "partial")
    ready = full and not review and not data["blockers"] and any(
        r["owner"] == "dut" and r["kind"] != "cover" for r in rows.values())
    ready &= all(s["exit_code"] == 0 for s in simulations)
    if clock_check and clock_check["exit_code"] != 0:
        ready = False
        if clock_check["exit_code"] == 2:
            errors.append("clock_check")
    code = 2 if errors else 1 if failures else 0 if ready else 3
    return dict(workflow_version=lv.VERSION, top=data["top"], spec=data["spec"], rows=rows,
                simulations=list(simulations), clock_check=clock_check,
                batches=batches, native_counts=dict(totals), errors=errors, counterexample_batches=failures,
                outcome={0: "ready_for_review", 1: "counterexample", 2: "audit_error", 3: "incomplete"}[code],
                module_signoff="blocked" if code else "manual_review_required", exit_code=code)


def render(result):
    counts = result["native_counts"]
    lines = [f"# {result['top']} 原规格审计", "",
             f"**{result['outcome']}** · {result['module_signoff']} · 共 {len(result['rows'])} 项",
             "", f"已审计批次累计 Lean 证明 {counts.get('proven', 0)}，覆盖见证 {counts.get('covered', 0)}，"
             f"核验反例 {counts.get('counterexample', 0)}，审计错误 {len(result['errors'])}。",
             "", "统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。"
             "环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。",
             "", "| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |", "|---|---|---|---|---|"]
    for key, row in result["rows"].items():
        refs = ", ".join(sorted({e["batch"] for e in row["evidence"]})) or "—"
        note = row["requirement"] + (" · " + row["blocker"] if row["blocker"] else "")
        lines.append(f"| {key} (L{row['line']}) | {row['kind']} / {row['owner']} | {row['status']} | {refs} | {note} |")
    if result["clock_check"]:
        c = result["clock_check"]
        lines.extend(["", "## 时钟结构检查", "",
                      f"[{c['outcome']}](clock_check/{c['file']}) · {c['detail']}"])
    lines.extend(["", "## 局部证据与独立性复核", ""])
    for name, b in result["batches"].items():
        lines.append(f"- [{name}]({name}/workflow_result.json) · {b['scope']} · {b['outcome']}")
        if b["error"]:
            lines.append(f"  - {b['error']}")
        lines.extend("  - " + w for w in b["warnings"])
    if result["simulations"]:
        lines.extend(["", "## 仿真记录复核（不计入 Lean）", ""])
        for sim in result["simulations"]:
            lines.append(f"- [{sim['profile']}]({sim['report']}) · 退出码 {sim['exit_code']} · "
                         f"异常拍 {sim['cycles']} · {sim['detail']}")
    return "\n".join(lines) + "\n"


def check_spec_lock(data, current):
    # Compare all schema-1 fields, including the hashes of the batch locks.
    if data.get("schema") == 1 and data.get("workflow_version") in ("1.4.0", "1.5.0", "1.5.1"):
        data = dict(data, workflow_version=lv.VERSION)
    lv.require_fixed(data, current)


def write_results(out, result):
    (out / "module_report_zh.md").write_text(render(result), encoding="utf-8")
    lv.ut.write_json(out / "module_result.json", result)
    print(result["top"], result["outcome"], result["module_signoff"], out)
    try:
        from report_html import export
        export(out)
    except Exception as err:
        # Optional presentation must never mask a checked counterexample or an audit error.
        print(f"HTML export failed: {err}. Retry with scripts/rtl2lean-locked report-html {out!s}", file=sys.stderr)
    return result["exit_code"]


def verify(args, native):
    data = lv.read(args.lock)
    config = Path(data["config"])
    check_spec_lock(data, snapshot(config))
    out = args.out.resolve()
    if any(out.is_relative_to(Path(b["model"]).resolve()) for b in data["batches"].values()):
        raise ValueError("spec output must be outside all model directories")
    out.mkdir(parents=True, exist_ok=False)
    lv.ut.write_json(out / "spec.lock.json", data)
    clock_check = None
    if data["clock_check"]:
        c = data["clock_check"]
        folder = out / "clock_check"
        try:
            rc = clocks(argparse.Namespace(out=folder, filelist=Path(c["filelist"]), clock=c["clock"],
                                          defines=c["defines"], top=data["top"], timeout=args.timeout), native)
            report = lv.read(folder / "clocks.json")
            clock_check = dict(outcome=report["outcome"], exit_code=rc, file="clocks.json",
                               detail=f"非主时钟正沿域 {report['non_root_or_negative_domains']}，"
                                      f"锁存器 {len(report['latches'])}")
        except (OSError, ValueError, KeyError, subprocess.TimeoutExpired) as exc:
            folder.mkdir(exist_ok=True)
            (folder / "error.txt").write_text(str(exc))
            clock_check = dict(outcome="preflight_error", exit_code=2, file="error.txt", detail=str(exc))
    results = {}
    for name, b in data["batches"].items():
        dest = out / name
        local = argparse.Namespace(model=Path(b["model"]), plan=Path(b["plan"]), lock=Path(b["lock"]),
                                   inventory=Path(b["inventory"]), out=dest, timeout=args.timeout,
                                   probe_seconds=0, use_cache=False)
        lv.verify(local, native)
        progress = dest / "result_progress.json"
        results[name] = (lv.read(dest / "workflow_result.json"), lv.read(progress) if progress.exists() else {})
    from mmu_checks import check_traces, gate_window
    sims = []
    for n, test in enumerate(data["simulations"]):
        folder = out / f"simulation.{n}"
        if test["profile"] == "l2tlb":
            check_traces(argparse.Namespace(out=folder, ports=Path(test["ports"]),
                                            trace=list(map(Path, test["traces"])), require_pair=True))
            report = lv.read(folder / "trace_result.json")
            issues = [i for t in report["traces"] for i in t["issues"]]
            detail = report["events"]
        else:
            report = gate_window(Path(test["traces"][0]))
            folder.mkdir()
            lv.ut.write_json(folder / "trace_result.json", report)
            issues = report["issues"]
            detail = {"same_address_accepted": report["same_address_accepted"]}
        sims.append(dict(profile=test["profile"], exit_code=report["exit_code"],
                         paired_refill=report.get("pair"),
                         cycles=[i["cycle"] for i in issues], detail=detail,
                         report=f"{folder.name}/trace_result.json"))
    check_spec_lock(data, snapshot(config))
    return write_results(out, evaluate(data, results, sims, clock_check))
