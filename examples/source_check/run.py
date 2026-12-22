"""Run in a fresh output directory. Use the example RTL, without changing the original locks."""

import concurrent.futures as cf
import json
import os
import shutil
import subprocess as sp
import sys
from pathlib import Path as P

from activation import check_activation
from wiring import check_wiring

from contrast import contrast
from replay import group
from sat import j, prepare
from score import mq, pmp


def prove(job):
    d, k, steps = job
    tag = k + str(steps)
    assume = "-set test_assume_ok 1" if "assume_ok" in j(d / "targets.json") else ""
    if d.parent.name in ["zero", "conditional", "registered"]:
        assume += " -set-init-zero"
    if d.parent.name in ("conditional", "registered"):
        assume += " -set paired 1"
    script = f"read_rtlil m.il; sat -seq {steps} -set-at 1 reset 1 -set reset 0 {assume} -prove test_{k} 1 -timeout 90 -dump_json {tag}.json -show-inputs -show test_{k}"
    log = d / (tag + ".txt")
    with log.open("w") as o:
        sp.run(
            ["yosys", "-Q", "-p", script], cwd=d, stdout=o, stderr=sp.STDOUT, check=True
        )
    lines = log.read_text()
    if "SAT proof finished - model found: FAIL!" in lines:
        result = "witness"
    elif "SAT proof finished - no model found: SUCCESS!" in lines:
        result = "bounded"
    else:
        raise RuntimeError(f"Check timeout or error in {log}")
    print(d, k, steps, result, flush=True)
    return [str(d), k, steps, result]


def main():
    if not __debug__:
        sys.exit("Run without python -O")
    if len(sys.argv) != 2:
        sys.exit("python3 run.py NEW_OUTPUT_DIRECTORY")
    out = P(sys.argv[1]).resolve()
    out.mkdir(parents=True)
    os.chdir(out)
    jobs = []
    for n, g in [
        ("ptwfilter", "monitor"),
        ("ptw", "directed"),
        ("ptw", "control"),
        ("ptw", "transactions"),
        ("tlbfa", "transactions"),
    ]:
        d = prepare(n, g)
        for k in j(d / "targets.json"):
            if k == "assume_ok":
                continue
            steps = 8
            if n == "tlbfa":
                steps = 6 if k == "goal_clear" else 4
            elif k in [
                "goal_credit",
                "credit_reserved",
                "forward_uncancelled",
            ] or k.startswith("goal_context"):
                steps = 12
            elif k == "goal_entries" and g == "transactions":
                steps = 5
            elif n == "ptw" and k != "goal_entries":
                steps = 12
            jobs.append((d, k, steps))
    assert len(jobs) == 45
    with cf.ThreadPoolExecutor(3) as pool:
        results = list(pool.map(prove, jobs))
        events = check_activation(pool, jobs)
        (out / "activation.json").write_text(json.dumps(events, indent=2) + "\n")
        controls = []
        for g in ["directed", "control", "transactions"]:
            d = P("ptw_" + g)
            a = P("zero") / d
            a.mkdir(parents=True)
            b = contrast(g, "conditional")
            c = contrast(g, "registered")
            for f in ["targets.json", "m.sv", "m.il"]:
                shutil.copy(d / f, a / f)
            shutil.copy(d / "targets.json", b / "targets.json")
            shutil.copy(d / "targets.json", c / "targets.json")
            for k in ["owner", "guest", "bitmap", "denied", "lower"]:
                for u in [a, b, c]:
                    controls.append((u, "goal_" + k, 12))
        results += list(pool.map(prove, controls))
        (out / "checks.json").write_text(json.dumps(results, indent=2) + "\n")
        list(
            pool.map(
                group, [P("ptwfilter_monitor")] + sorted({d for d, k, s in controls})
            )
        )
    check_wiring()
    mq()
    pmp()


if __name__ == "__main__":
    main()
