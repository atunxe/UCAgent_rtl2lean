"""Recheck the reviewed Dec. 10 L2TLB and Wrapper batches in a fresh directory."""
import argparse
from pathlib import Path
import json
import subprocess


def make_config(root, specs, top):
    name = top.lower()
    base = root / name
    spec = specs / name
    cfg = dict(top=top, spec=str(spec / "outputs" / (top + "_design_document_zh.md")),
               filelist=str(spec / "inputs" / top / "filelist.f"), batches=[],
               clock="clock", defines=["SYNTHESIS"])

    def batch(tag, folder, scope="slice", parent=None, lock="model", inv="evidence"):
        links = {}
        if parent:
            plan = Path(json.loads((folder / f"config_{lock}.lock.json").read_text())["plan"]["path"])
            tags = [s.strip()[1:-1] for s in plan.read_text().splitlines() if s.startswith("<")]
            for local in tags[2:]:
                links["/".join(tags[:2] + [local])] = "CK-" + parent[local[3:]]
        cfg["batches"].append(dict(name=tag, scope=scope, map=links,
                                   lock=str(folder / f"config_{lock}.lock.json"),
                                   inventory=str(folder / f"config_{inv}.json")))

    if top == "L2TLB":
        cfg["simulations"] = [dict(profile="l2tlb", ports=str(base / "system/ports.json"),
                                   traces=[str(base / "system/run03" / (s + ".jsonl.gz"))
                                           for s in ("normal0", "wfi_busy", "io_sfence_valid3",
                                                     "io_sfence_valid8", "preempt")])]
        cfg["owners"] = {"CK-API-REQ": "environment", "CK-API-RESP-READY": "dut"}
        cfg["blockers"] = {"CK-PERF-COUNTER": "第 10 路四拍后恒零，19 路非零覆盖仍需裁定"}
        batch("words", base, lock="words", inv="words", parent={
            "ADMIT": "ADMIT-COUNT", "PRIORITY": "ADMIT-COUNT", "PAYLOAD": "ADMIT-COUNT",
            "ALIGN": "MEM-REQ-FORMAT", "SOURCE": "MEM-REQ-FORMAT", "ISSUE": "FLUSH-DRAIN",
            "BACKPRESSURE": "WFI-SAFE", "FLUSH": "FLUSH-DRAIN", "REFILL": "FLUSH-DRAIN",
            "SECTOR": "MEM-RESP-ASSEMBLE", "DISPATCH": "MISS-DISPATCH"})
        batch("arb", base / "arb", lock="visible", parent={
            "API-RESP-READY": "API-RESP-READY", "PRIORITY": "RESP-COMPLETE",
            "COLLISION": "COVER-BOUNDARY"})
        batch("temporal", base / "temporal", parent={
            "PERF-ZERO": "PERF-COUNTER", "WFI-SAFE": "WFI-SAFE", "COVER-RECOVERY": "COVER-RECOVERY"})
        batch("next", base / "next", parent={
            "COUNT": "ADMIT-COUNT", "RANGE": "ADMIT-COUNT", "SUPPRESS": "FLUSH-DRAIN", "SLOT": "FLUSH-DRAIN"})
    else:
        cfg["simulations"] = [dict(profile="wrapper_a",
                                   traces=[str(base / "output/extended/v5/withdraw.log")])]
        cfg["owners"] = {k: "environment" for k in ("CK-REQ-HANDSHAKE", "CK-D-BITS", "CK-BIST-QUIESCE")}
        cfg["blockers"] = {"CK-MEM-GATE": "原 RTL 仿真中 WFI 门控与背压保持冲突，需裁定撤销及恢复语义"}
        for tag in "control timecone perf drain egress acktop history queue bist".split():
            batch(tag, base / "checks" / tag, "cone" if tag == "acktop" else "slice")
    return cfg


if __name__ == "__main__":
    home = Path.home()
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("out", type=Path)
    p.add_argument("--wf", type=Path, default=Path(__file__).resolve().with_name("rtl2lean-locked"))
    p.add_argument("--projects", type=Path, default=home / "projects/rtl2lean-verify")
    p.add_argument("--specs", type=Path, required=True, help="RTL2Spec batch containing l2tlb/ and l2tlbwrapper/")
    p.add_argument("--top", choices=["L2TLB", "L2TLBWrapper"], help="run one of the two audits")
    args = p.parse_args()
    args.projects = args.projects.resolve(strict=True)
    args.specs = args.specs.resolve(strict=True)
    args.wf = args.wf.absolute()
    for top, count, proofs in (("L2TLB", 16, 48), ("L2TLBWrapper", 18, 12)):
        if args.top and args.top != top:
            continue
        dest = args.out.resolve() / top
        dest.mkdir(parents=True)
        cfg, lock = dest / "config.json", dest / "spec.lock.json"
        config = make_config(args.projects, args.specs, top)
        for batch in config["batches"]:
            migrated = dest / "models" / batch["name"]
            subprocess.run([args.wf, "migrate-model", "--lock", batch["lock"], "--out", migrated], check=True)
            batch["lock"] = str(migrated / "model.lock.json")
        cfg.write_text(json.dumps(config, indent=2, ensure_ascii=False))
        subprocess.run([args.wf, "lock-spec", "--config", cfg, "--lock", lock], check=True)
        rc = subprocess.run([args.wf, "verify-spec", "--lock", lock, "--out", dest / "audit"]).returncode
        result = json.loads((dest / "audit/module_result.json").read_text())
        totals = result["native_counts"]
        cycles = [117] if top == "L2TLB" else [39]
        sim = json.loads((dest / "audit/simulation.0/trace_result.json").read_text())
        if top == "L2TLB" and (not sim["pair"] or sim["events"]["stale_suppressed"] != 2):
            raise SystemExit("missing fresh/flush refill contrast")
        if (rc != 1 or result["clock_check"]["exit_code"] != 3 or
                result["simulations"][0]["cycles"] != cycles or
                len(result["rows"]) != count or totals["proven"] != proofs or
                totals["counterexample"] != 1 or totals["covered"] != 2 or result["module_signoff"] != "blocked"):
            raise SystemExit(f"unexpected result for {top}")
        print(top, "expected blockers reproduced", totals, flush=True)
