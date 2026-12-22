from sat import j, re, root, sp


def replay(job):
    d, k, steps = job
    n, g = d.name.split("_")[:2]
    src = root / n / "sources"
    top = j(root / n / "bundle.json")["groups"][g]["top"]
    tag = k + str(steps)
    data = (d / (tag + ".txt")).read_text()
    ports = {
        v: int(w or "0") + 1
        for w, v in re.findall(
            r"\binput\s+(?:\[(\d+):0\]\s+)?(\w+)",
            (d / "m.sv").read_text().split(");", 1)[0],
        )
    }
    sam = [{} for i in range(steps)]
    for i, key, bits in re.findall(
        r"^\s+(\d+)\s+\\(\w+)\s+\S+\s+\S+\s+([01x]+)\s*$", data, re.M
    ):
        if key in ports:
            sam[int(i) - 1][key] = int(bits.replace("x", "0"), 2)
    assert all(set(v) == set(ports) for v in sam), (d, k, set(ports) - set(sam[0]))
    signals = (
        "active fire io_resp_valid io_resp_ready io_llptw_valid io_llptw_ready io_mem_req_valid io_hptw_req_valid io_bitmap_req_valid io_req_bits_bitmapCheck_jmp_bitmap_check io_req_bits_stage1Hit io_req_bits_req_info_s2xlate io_refill_level io_hptw_resp_valid io_hptw_resp_bits_h_resp_gpf gfail io_resp_bits_h_resp_gpf io_bitmap_resp_valid io_bitmap_resp_ready cfseen io_resp_bits_resp_entry_0_cf deny io_resp_bits_resp_entry_0_af io_pmp_resp_ld io_pmp_resp_mmio dut.sent_to_pmp io_mem_resp_bits cancel io_hptw_req_ready io_bitmap_req_ready io_mem_req_ready io_mem_resp_valid dut.w_hptw_resp dut.w_last_hptw_resp dut.mem_addr_update io_hptw_resp_bits_h_resp_gaf"
        if n == "ptw"
        else "counter io_tlb_req_0_valid io_tlb_req_0_ready do_enq io_ptw_resp_valid hits flushNow d2 cancelled io_tlb_resp_valid"
    ).split()
    if d.parent.name in ("conditional", "registered"):
        signals += ["paired", "hp", "bp", "mp", "checked_pmp"]
    code = (
        "module bench;\n"
        + "".join(f"bit [{w - 1}:0] {v};\n" for v, w in ports.items())
        + top
        + " u("
        + ",".join(f".{p}({p})" for p in ports)
        + ");\ninitial begin\n"
    )
    code += '$display("cycle ok assume ' + " ".join(signals) + '");\n'
    for i, vals in enumerate(sam):
        code += (
            "".join(f"{p}={ports[p]}'h{v:x}; " for p, v in vals.items() if p != "clock")
            + "\n"
        )
        code += (
            '#2; $display("'
            + str(i)
            + " "
            + " ".join(["%h"] * (2 + len(signals)))
            + '",u.test_'
            + k
            + ","
            + ("u.test_assume_ok" if "assume_ok" in j(d / "targets.json") else "1'b1")
            + ","
            + ",".join("u." + s for s in signals)
            + "); #2; clock=1; #2; clock=0; #2;\n"
        )
    code += "$finish; end endmodule\n"
    (d / (tag + ".sv")).write_text(code)
    rtl = src / "replay/src/candidate/PTW.sv" if n == "ptw" else src / "rtl/DelayN_6.sv"
    if d.parent.name in ("conditional", "registered"):
        rtl = "ptw.sv"

    return code, rtl


def group(d):
    content = ""
    tags = []
    for f in sorted(d.glob("goal*.json")):
        k, steps = re.match(r"(.*?)(\d+)$", f.stem).groups()
        code, rtl = replay((d, k, int(steps)))
        content += code.replace(
            "module bench;", "module bench_" + f.stem + ";"
        ).replace(
            "initial begin",
            'integer sel; initial if ($value$plusargs("sel=%d",sel) && sel=='
            + str(len(tags))
            + ") begin",
        )
        tags.append(f.stem)
    if not tags:
        return
    content += (
        "module run;\n"
        + "".join("bench_" + k + " b" + str(i) + "();\n" for i, k in enumerate(tags))
        + "endmodule\n"
    )
    (d / "run.sv").write_text(content)
    with (d / "build.txt").open("w") as log:
        sp.run(
            [
                "verilator",
                "--binary",
                "--timing",
                "-DSYNTHESIS",
                "-j",
                "3",
                "--top-module",
                "run",
                "-Wno-fatal",
                "-Wno-PINMISSING",
                "run.sv",
                "m.sv",
                rtl,
            ],
            cwd=d,
            stdout=log,
            stderr=sp.STDOUT,
            check=True,
        )
    for i, k in enumerate(tags):
        trace = sp.check_output(["obj_dir/Vrun", "+sel=" + str(i)], cwd=d, text=True)
        trace = trace.split("\n- ")[0] + "\n"
        (d / (k + ".trace")).write_text(trace)
        rows = [l.split() for l in trace.splitlines() if l[0].isdigit()]
        if d.parent.name in ("conditional", "registered"):
            assert all(a[-5] == "1" for a in rows)
        assert (
            any(a[1] == "0" for a in rows)
            and all(a[2] == "1" for a in rows)
            and len(rows) == int(re.search(r"[0-9]+$", k).group())
        )
        print(
            d,
            k,
            [i for i, a in enumerate(rows) if a[1] == "0"],
            [i for i, a in enumerate(rows) if a[2] != "1"],
            flush=True,
        )
