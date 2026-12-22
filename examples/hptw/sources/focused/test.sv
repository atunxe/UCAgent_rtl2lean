module test;
 bit clk,rst,req,resp,deny;
 logic [37:0] vpn;
 logic [3:0] mode;
 logic [47:0] pmp,mem;
 logic ready,mv;
 HPTW dut(.clock(clk),.reset(rst),.io_req_valid(req),.io_req_ready(ready),
  .io_req_bits_gvpn(vpn),.io_csr_hgatp_mode(mode),.io_mem_req_ready(1'b1),
  .io_mem_resp_valid(resp),.io_mem_resp_bits(64'h801),.io_pmp_resp_ld(deny),
  .io_pmp_req_bits_addr(pmp),.io_mem_req_bits_addr(mem),.io_mem_req_valid(mv),.io_sfence_valid(0), .io_csr_satp_changed(0), .io_csr_vsatp_changed(0), .io_csr_hgatp_vmid(0), .io_csr_hgatp_ppn(0), .io_csr_hgatp_changed(0), .io_csr_mbmc_BME(0), .io_csr_mbmc_CMODE(0), .io_csr_priv_virt_changed(0), .io_csr_mPBMTE(0), .io_req_bits_source(0), .io_req_bits_id(0), .io_req_bits_ppn(0), .io_req_bits_l3Hit(0), .io_req_bits_l2Hit(0), .io_req_bits_l1Hit(0), .io_req_bits_bypassed(0), .io_req_bits_bitmapCheck_jmp_bitmap_check(0), .io_req_bits_bitmapCheck_pte(0), .io_req_bits_bitmapCheck_ptes_0(0), .io_req_bits_bitmapCheck_ptes_1(0), .io_req_bits_bitmapCheck_ptes_2(0), .io_req_bits_bitmapCheck_ptes_3(0), .io_req_bits_bitmapCheck_ptes_4(0), .io_req_bits_bitmapCheck_ptes_5(0), .io_req_bits_bitmapCheck_ptes_6(0), .io_req_bits_bitmapCheck_ptes_7(0), .io_req_bits_bitmapCheck_hitway(0), .io_req_bits_bitmapCheck_fromSP(0), .io_req_bits_bitmapCheck_SPlevel(0), .io_resp_ready(0), .io_mem_mask(0), .io_pmp_resp_mmio(0), .io_bitmap_req_ready(0), .io_bitmap_resp_valid(0), .io_bitmap_resp_bits_cf(0), .io_l0_way_info(0));
 task automatic tick; #2; clk=1; #2; clk=0; #2; endtask
 int candidate,mismatches,checks;
 task automatic walk(input int m,a,b,blocked);
   logic [47:0] checked;
   rst=1; mode=m; vpn=(38'(a) << (m==8?18:27)) | (38'(b) << (m==8?9:18)) | 3;
   tick(); rst=0; req=1; #1; if (!ready) $fatal;
   tick(); req=0;
   if (!dut.sent_to_pmp || pmp!=a*8) $fatal(1,"root PMP %h",pmp);
   tick(); if (!mv || mem!=a*8) $fatal(1,"root mem");
   tick(); resp=1; tick(); resp=0; deny=blocked; #1;
   if (!dut.sent_to_pmp) $fatal(1,"intermediate PMP");
   checked=pmp; tick(); deny=0; #1;
   if (blocked) begin if(mv) $fatal(1,"denial ignored"); end
   else begin
    if (!mv || mem!=48'h2000+b*8) $fatal(1,"second mem %h",mem);
    mismatches+=(checked!=mem); checks++;
    if(a==1 && b==2) $display("mode=%0d pmp=%h mem=%h",m,checked,mem);
   end
 endtask
 initial begin
  if (!$value$plusargs("candidate=%d",candidate)) $fatal;
  for(int m=8;m<=9;m++)
   for(int a=1;a<=4;a++)
    for(int b=1;b<=4;b++)
     for(int c=0;c<=1;c++) walk(m,a,b,c);
  $display("allow=%0d mismatch=%0d deny_checks=32",checks,mismatches);
  if(mismatches!=(candidate?0:24)) $fatal;
  $finish;
 end
endmodule

