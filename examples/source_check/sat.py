import json
import re
import subprocess as sp
from pathlib import Path as P

root = P(__file__).resolve().parents[1]


def j(f):
    return json.loads(f.read_bytes())


def prepare(n, g):
    src = root / n / "sources"
    out = P(n + "_" + g)
    out.mkdir(exist_ok=True)
    meta = j(root / n / "bundle.json")["groups"][g]
    goals = [
        p["id"].split("_", 1)[1]
        for p in j(root / n / meta["result"])["properties"]
        if p["status"] == "unresolved" and p["kind"] == "assert"
    ]
    fs = [root / n / f for f in (root / n / meta["filelist"]).read_text().splitlines()]
    top = meta["top"]
    code = fs.pop().read_text()
    rtl = src / "rtl" / (meta["top"] + ".sv")
    fs = [
        (
            src / "replay/src/candidate" / p.name
            if (src / "replay/src/candidate" / p.name).exists()
            else p
        )
        for p in fs
    ]
    if n == "ptwfilter":
        old = rtl.read_text().rsplit("endmodule", 1)[0]
        assert code.startswith(old)
        code = (src / "replay/src/candidate/PTWFilter.sv").read_text().rsplit(
            "endmodule", 1
        )[0] + code[len(old) :]
    # Turn the sampled expressions into named combinational outputs, preserving existing sequential monitor state.
    expr = {}

    def replace(m):
        key, kind, body = m.groups()
        if kind == "assume":
            assert "assume_ok" not in expr
            expr["assume_ok"] = body
        elif key in goals:
            expr[key] = body
        return ""

    code = re.sub(
        r"\b(\w+)\s*:\s*(assert|cover|assume)(?: property)?\s*\((.*?)\);",
        replace,
        code,
        flags=re.S,
    )
    if n == "ptwfilter":
        expr["credit_reserved"] = (
            "io_tlb_req_0_ready == ({1'b0,counter} + {4'b0,do_enq} + {4'b0,io_tlb_req_0_valid} <= 5'd8)"
        )
        expr["forward_uncancelled"] = (
            "!run || io_tlb_resp_valid==(hadHit && !cancelled && !d2)"
        )
    assert set(goals) <= set(expr), set(goals) - set(expr)
    gate = {"ptw": "!started || reset || ", "tlbfa": "reset || ", "ptwfilter": ""}[n]
    wires = "".join(
        f"(* keep *) wire test_{k} = {gate}({v});\n" for k, v in expr.items()
    )
    code = code.replace("endmodule", wires + "endmodule")
    (out / "m.sv").write_text(code)
    script = (
        "read_verilog -sv -formal -DSYNTHESIS "
        + " ".join(map(str, fs))
        + " m.sv\nhierarchy -top "
        + top
        + "\nproc; flatten; opt; async2sync; opt; memory_map; opt; write_rtlil m.il\n"
    )
    (out / "prepare.ys").write_text(script)
    with (out / "prep.txt").open("w") as log:
        rc = sp.run(
            ["yosys", "-Q", "prepare.ys"], cwd=out, stdout=log, stderr=sp.STDOUT
        )
    assert not rc.returncode, out
    (out / "targets.json").write_text(json.dumps(list(expr)))
    return out
