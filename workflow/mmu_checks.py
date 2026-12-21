"""Structural clock diagnostics and an independent, bounded L2TLB trace scoreboard."""
from collections import Counter, defaultdict
import gzip
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

import locked_verify as lv
from spec_audit import IDENT, sources


def domains(module, clock):
    port = module["ports"][clock]
    if port["direction"] != "input" or len(port["bits"]) != 1:
        raise ValueError("clock must be a scalar input")
    root = port["bits"][0]
    groups = defaultdict(list)
    drivers = {}
    latches = []
    for name, c in module["cells"].items():
        typ, con, params = c["type"], c["connections"], c["parameters"]
        if "latch" in typ:
            latches.append(name)
        if "Y" in con and len(con["Y"]) == 1:
            drivers[con["Y"][0]] = name
        for pin in ("CLK", "WR_CLK", "RD_CLK"):
            if pin not in con:
                continue
            enable = params.get(pin + "_ENABLE", "1" * len(con[pin]))[::-1]
            polarity = params.get(pin + "_POLARITY", "x" * len(con[pin]))[::-1]
            for bit, active, edge in zip(con[pin], enable, polarity, strict=True):
                if active != "0":
                    groups[bit, edge].append(dict(name=name, type=typ, pin=pin))
    records = []
    for (bit, edge), loads in groups.items():
        names = [k for k, v in module["netnames"].items() if v["bits"] == [bit]]
        records.append(dict(net=bit, aliases=sorted(names, key=len)[:8], driver=drivers.get(bit),
                            polarity=edge, root_posedge=bit == root and edge == "1",
                            counts=dict(Counter(v["type"] for v in loads)), loads=loads))
    bad = sum(not r["root_posedge"] for r in records)
    return dict(domains=records, latches=latches, non_root_or_negative_domains=bad,
                outcome="review_required" if bad or latches else "no_clock_obstacle_detected",
                exit_code=3 if bad or latches else 0)


def preflight(args):
    out = args.out.resolve()
    paths = sources(args.filelist.resolve())
    if (not IDENT.fullmatch(args.top) or not IDENT.fullmatch(args.clock)
            or any(not re.fullmatch(r"\w+(?:=[A-Za-z0-9_]+)?", s) for s in args.defines)
            or any(not re.fullmatch(r"[/A-Za-z0-9_ .+-]+", str(p)) for p in paths)):
        raise ValueError("unsupported top, clock, define or RTL path")
    out.mkdir(parents=True, exist_ok=False)
    opts = " ".join("-D" + s for s in args.defines)
    files = " ".join(f'"{p}"' for p in paths)
    script = (f"read_verilog -formal -sv -noopt {opts} {files}\n"
              f"hierarchy -check -top {args.top}\nproc -noopt\nflatten -scopename\n"
              "delete t:$scopeinfo\ncheck -assert\nopt_expr -keepdc -noclkinv\n"
              "memory -nomap -nordff -nowiden -nosat\nmemory_nordff\nwrite_json coarse.json\n")
    (out / "inspect.ys").write_text(script)
    inputs = {str(p): lv.sha(p) for p in [args.filelist.resolve(), *paths, *lv.dep_files(paths, [])]}
    with tempfile.TemporaryDirectory(dir=out) as tmp, (out / "yosys.log").open("w") as log:
        code = subprocess.run([os.environ.get("YOSYS", "yosys"), "-QT", str(out / "inspect.ys")],
                              cwd=tmp, timeout=args.timeout, stdout=log, stderr=subprocess.STDOUT).returncode
        if code:
            raise ValueError(f"Yosys preflight failed, see {out}/yosys.log")
        module = lv.read(Path(tmp) / "coarse.json")["modules"][args.top]
        result = domains(module, args.clock)
    lv.require_fixed(inputs, {p: lv.sha(Path(p)) for p in inputs})
    result.update(top=args.top, clock=args.clock, defines=args.defines, inputs=inputs,
                  scope="structural_only")
    lv.ut.write_json(out / "clocks.json", result)
    print(args.top, result["outcome"], "latches", len(result["latches"]))
    for d in result["domains"]:
        if not d["root_posedge"]:
            print(d["aliases"][:2], d["counts"], d["driver"])
    return result["exit_code"]


SECTOR = "_cache_io_refill_bits_sel_pte_dup_2_T"
RESP = "io_tlb_0_resp"
A = "auto_out_a"
D = "auto_out_d"
WFI = "_wfiReq_delay_io_out"


def score(frames, ports):
    """Pre-edge samples. D has no ready. Profile assumes non-interleaved 64-byte reads."""
    inputs, outputs = ports["input"], ports["output"]
    required_in = {"reset", A+"_ready", RESP+"_ready", D+"_valid", D+"_bits_source",
                   D+"_bits_data", D+"_bits_size", D+"_bits_opcode"}
    required_out = {A+"_valid", A+"_bits_source", A+"_bits_address", RESP+"_valid",
                    "refill_valid", "flush", WFI, SECTOR}
    if not required_in <= inputs.keys() or not required_out <= outputs.keys() or D+"_ready" in outputs:
        raise ValueError("need L2TLB monitor ports with implicit D ready")
    if inputs[D+"_bits_data"][1] != 256 or outputs[SECTOR][1] != 512:
        raise ValueError("need 256-bit data and 512-bit sector monitor")
    if not any(k.startswith(RESP+"_bits_") for k in outputs):
        raise ValueError("missing response payload")
    pending, held, issues, events = {}, {}, [], Counter()
    transactions = []
    active = None
    last = -1
    live = False
    for t, i, o in frames:
        if t != last + 1 or not isinstance(i, dict) or not isinstance(o, dict):
            raise ValueError(f"need consecutive [cycle, inputs, outputs] from 0, got {t}")
        for values, schema in ((i, inputs), (o, outputs)):
            for k, v in values.items():
                if k not in schema or not isinstance(v, int) or not 0 <= v < 1 << schema[k][1]:
                    raise ValueError(f"unknown or invalid signal {k} at {t}")
        last = t
        if i.get("reset"):
            pending.clear()
            held.clear()
            active = None
            continue
        live = True
        gate = bool(o.get("flush") or o.get(WFI))
        for channel in (A, RESP):
            valid = o.get(channel+"_valid", 0)
            payload = {k: v for k, v in o.items() if k.startswith(channel+"_bits_") and v}
            old = held.pop(channel, None)
            if old is not None and (not valid or old != payload):
                diff = {k: [old.get(k, 0), payload.get(k, 0)] for k in sorted(old.keys() | payload.keys())
                        if old.get(k, 0) != payload.get(k, 0)}
                issues.append(dict(cycle=t, rule="stall_hold", channel=channel, valid=valid,
                                   gate_active=gate, changes=diff))
            if valid and not i.get(channel+"_ready"):
                held[channel] = payload
                events[channel+"_stall"] += 1
        if o.get("flush"):
            for entry in pending.values():
                entry["stale"] = True
        if o.get(A+"_valid"):
            if gate:
                issues.append(dict(cycle=t, rule="issue_during_gate"))
            if i.get(A+"_ready"):
                src = o.get(A+"_bits_source", 0)
                addr = o.get(A+"_bits_address", 0)
                if src in pending or addr & 63:
                    issues.append(dict(cycle=t, rule="busy_source_or_alignment", source=src))
                pending[src] = dict(start=t, address=addr, stale=bool(o.get("flush")))
                events["accepted"] += 1
        refill = bool(o.get("refill_valid"))
        if not i.get(D+"_valid"):
            if refill:
                issues.append(dict(cycle=t, rule="refill_without_d"))
            continue
        src = i.get(D+"_bits_source", 0)
        if (src not in pending or active not in (None, src) or
                i.get(D+"_bits_size") != 6 or i.get(D+"_bits_opcode") != 1):
            issues.append(dict(cycle=t, rule="d_order_source_or_format", source=src))
            continue
        entry = pending[src]
        data = i.get(D+"_bits_data", 0)
        if "low" not in entry:
            active = src
            entry["low"] = data
            if refill:
                issues.append(dict(cycle=t, rule="early_refill", source=src))
            continue
        active = None
        del pending[src]
        events["completed"] += 1
        if src >= 7:
            if entry["stale"] and refill:
                issues.append(dict(cycle=t, rule="stale_refill", source=src))
            events["special_unchecked"] += 1
        elif entry["stale"]:
            if refill:
                issues.append(dict(cycle=t, rule="stale_refill", source=src))
            else:
                events["stale_suppressed"] += 1
                transactions.append(dict(**entry, high=data, source=src, end=t, wfi=o.get(WFI, 0)))
        else:
            if not refill or o.get(SECTOR, 0) != (data << 256) | entry["low"]:
                issues.append(dict(cycle=t, rule="missing_or_corrupt_refill", source=src))
            else:
                events["fresh_assembled"] += 1
                transactions.append(dict(**entry, high=data, source=src, end=t, wfi=o.get(WFI, 0)))
    if not live:
        raise ValueError("no active frames")
    return dict(frames=last+1, events=dict(events), issues=issues, transactions=transactions,
                pending=sorted(pending), unfinished_stalls=sorted(held))


def check_traces(args):
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=False)
    digests = {p: lv.sha(p) for p in [args.ports, *args.trace]}
    ports = lv.read(args.ports)
    results, counts = [], Counter()
    for path in args.trace:
        with (gzip.open if path.suffix == ".gz" else open)(path, "rt", encoding="utf-8") as stream:
            result = score(map(json.loads, stream), ports)
        result.update(path=str(path.resolve()), sha256=lv.sha(path))
        results.append(result)
        counts.update(result["events"])
    # WFI gates new requests. The response side can still drain under WFI.
    def signatures(stale):
        return {(v["source"], v["address"], v["low"], v["high"])
                for r in results for v in r["transactions"] if v["stale"] == stale}
    pair = bool(signatures(True) & signatures(False))
    incomplete = ((args.require_pair and not pair) or not counts["accepted"] or counts["special_unchecked"]
                  or any(r["pending"] or r["unfinished_stalls"] for r in results))
    code = 1 if any(r["issues"] for r in results) else 3 if incomplete else 0
    if any(lv.sha(p) != digest for p, digest in digests.items()):
        raise ValueError("simulation inputs changed during check")
    report = dict(scope="simulation_only", traces=results, events=dict(counts), pair=pair,
                  ports_sha256=lv.sha(args.ports), exit_code=code)
    lv.ut.write_json(out / "trace_result.json", report)
    print("simulation only", dict(counts), "issues", sum(len(r["issues"]) for r in results), "exit", code)
    return code


def gate_window(path):
    """Review the Wrapper monitor's printed A-channel window only."""
    samples = re.findall(r"^n=(\d+) A=([01]) ready=([01]) WFI=([01]) delayed=([01]) "
                         r"flush=([01]) address=([a-fA-F0-9]+)\s*$", path.read_text(), re.M)
    issues, recoveries = [], []
    held = withdrawn = prev = None
    stalls = 0
    for cycle, valid, ready, wfi, delayed, flush, addr in samples:
        t = int(cycle)
        address = int(addr, 16)
        if prev is not None and t != prev + 1:
            raise ValueError(f"incomplete A window at {t}")
        if held is not None and (valid != "1" or held != address):
            issues.append(dict(cycle=t, rule="strict_A_hold", delayed_wfi=int(delayed),
                               flush=int(flush), before=held, after=address, valid=int(valid)))
            withdrawn = held
        if valid == "1" and ready == "1" and address == withdrawn:
            recoveries.append(t)
            withdrawn = None
        held = address if valid == "1" and ready == "0" else None
        stalls += int(held is not None)
        prev = t
    return dict(scope="A_valid_address_window", path=str(path), samples=len(samples),
                same_address_accepted=recoveries, issues=issues,
                exit_code=1 if issues else 3 if not stalls or held is not None else 0)
