"""Check whether relevant scenarios are reachable at the selected SAT depths."""

import subprocess as sp

from sat import j


def triggers(n):
    if n == "ptw":
        return {
            key: "started && !reset && (" + value + ")"
            for key, value in {
                "owner": "!active",
                "entries": "active && hit && io_resp_valid",
                "guest": "active && gfail && io_resp_valid",
                "lower": "io_llptw_valid",
                "bitmap": "active && ordinary && cfseen && io_resp_valid",
                "denied": "active && ordinary && deny && !havepte && io_resp_valid",
                "recover": "flushed",
            }.items()
        }
    if n == "tlbfa":
        return {
            "result": "!reset && check_resp",
            "write": "!reset && (mask || visible || overrun || check_touch)",
            "clear": "!reset && gone",
        }
    return {
        "credit": "counter==7 && do_enq && io_tlb_req_0_valid",
        "payload": "run && wrote",
        "no_duplicate": "run && dup",
        "head": "run && io_ptw_req_0_valid",
        "forward": "run && hadHit && !d2",
        "data": "run && io_tlb_resp_valid",
        "clear": "run && |cleared",
        "priority": "run && io_tlb_resp_valid",
        "timing": "run && d2",
        "purge": "cancelled",
        "reset_state": "wasReset",
        **{f"context{i}": f"run && io_ptw_resp_valid && hits[{i}]" for i in range(8)},
    }


def add_probes(d):
    expr = triggers(d.name.split("_")[0])
    wires = "".join(f"(* keep *) wire probe_{k} = {v};\n" for k, v in expr.items())
    src = (d / "m.sv").read_text()
    (d / "probes.sv").write_text(src.replace("endmodule", wires + "endmodule"))
    script = (
        (d / "prepare.ys")
        .read_text()
        .replace(" m.sv", " probes.sv")
        .replace("m.il", "probes.il")
    )
    (d / "probes.ys").write_text(script)
    with (d / "probes.log").open("w") as o:
        sp.run(
            ["yosys", "-Q", "probes.ys"], cwd=d, stdout=o, stderr=sp.STDOUT, check=True
        )


def activate(job):
    d, k, steps = job
    assume = "-set test_assume_ok 1" if "assume_ok" in j(d / "targets.json") else ""
    script = f"read_rtlil probes.il; sat -seq {steps} -set-at 1 reset 1 -set reset 0 {assume} -prove probe_{k[5:]} 0 -timeout 60"
    log = d / (k + ".activation.txt")
    with log.open("w") as o:
        sp.run(
            ["yosys", "-Q", "-p", script], cwd=d, stdout=o, stderr=sp.STDOUT, check=True
        )
    s = log.read_text()
    if "SAT proof finished - model found: FAIL!" in s:
        state = "reached"
    elif "SAT proof finished - no model found: SUCCESS!" in s:
        state = "not_reached"
    else:
        raise RuntimeError(str(log))
    print(d, k, steps, state, flush=True)
    return [str(d), k, steps, state]


def check_activation(pool, jobs):
    pairs = [job for job in jobs if job[1].startswith("goal_")]
    list(pool.map(add_probes, sorted({d for d, k, s in pairs})))
    return list(pool.map(activate, pairs))
