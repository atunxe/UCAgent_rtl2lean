from sat import P, root, sp


def contrast(g, variant):
    d = P("ptw_" + g)
    c = P(variant) / d
    c.mkdir(exist_ok=True, parents=True)
    rtl = root / "ptw/sources/replay/src/candidate/PTW.sv"
    body = (
        rtl.read_text()
        .replace("module PTW(", "module PTW(output checked_pmp,", 1)
        .replace(
            "endmodule",
            "assign checked_pmp=sent_to_pmp && !mem_addr_update;\nendmodule",
        )
    )
    (c / "ptw.sv").write_text(body)
    code = (
        (d / "m.sv")
        .read_text()
        .replace("PTW dut(.*);", "wire checked_pmp; PTW dut(.*);")
    )
    assert code.count("if(ordinary&&!havepte&&!pending&&") == 1
    code = code.replace(
        "if(ordinary&&!havepte&&!pending&&",
        "if(checked_pmp&&ordinary&&!havepte&&!pending&&",
    )
    ctrl = """
 reg hp, bp, mp;
 always @(posedge clock) begin
   if(reset || cancel || fire || (io_resp_valid && io_resp_ready) || (io_llptw_valid && io_llptw_ready)) begin
     hp<=0; bp<=0; mp<=0;
   end else begin
     if(io_hptw_resp_valid) hp<=0;
     if(io_hptw_req_valid && io_hptw_req_ready) hp<=1;
     if(io_bitmap_resp_valid && io_bitmap_resp_ready) bp<=0;
     if(io_bitmap_req_valid && io_bitmap_req_ready) bp<=1;
     if(io_mem_resp_valid) mp<=0;
     if(io_mem_req_valid && io_mem_req_ready) mp<=1;
   end
 end
 (* keep *) wire paired= reset || ((!io_hptw_resp_valid || hp) && (!io_bitmap_resp_valid || bp) && (!io_mem_resp_valid || mp));
"""
    if variant == "registered":
        # L2TLB.sv 7697-7698 and 13501-13502. An enabled PTE write
        # becomes visible on the next sample. Its value is unconstrained.
        ctrl = ctrl.replace("wire paired=", "wire requests_paired=")
        ctrl += """
 reg [63:0] last_data;
 reg allow_write;
 always @(posedge clock) begin
   last_data <= io_mem_resp_bits;
   allow_write <= !reset && io_mem_resp_valid;
 end
 (* keep *) wire paired = requests_paired && (reset || allow_write || io_mem_resp_bits == last_data)
                            && (!reset || io_mem_resp_bits == 0);
"""
    (c / "m.sv").write_text(code.replace("endmodule", ctrl + "endmodule"))
    (c / "prepare.ys").write_text(
        (d / "prepare.ys").read_text().replace(str(rtl), "ptw.sv")
    )
    with (c / "prep.txt").open("w") as o:
        sp.run(
            ["yosys", "-Q", "prepare.ys"], cwd=c, stdout=o, stderr=sp.STDOUT, check=True
        )
    return c
