module test;
 bit clk,rst,rv,req,accept;
 logic [37:0] vpn,issuevpn;
 logic ready,issue;
 PTWFilter d(.io_sfence_valid(0), .io_csr_satp_asid(0), .io_csr_satp_changed(0), .io_csr_vsatp_asid(0), .io_csr_vsatp_changed(0), .io_csr_hgatp_vmid(0), .io_csr_hgatp_changed(0), .io_csr_priv_virt_changed(0), .io_tlb_req_0_bits_s2xlate(0), .io_tlb_req_0_bits_getGpa(0), .io_ptw_resp_bits_s2xlate(0), .io_ptw_resp_bits_s1_entry_tag(0), .io_ptw_resp_bits_s1_entry_asid(0), .io_ptw_resp_bits_s1_entry_vmid(0), .io_ptw_resp_bits_s1_entry_n(0), .io_ptw_resp_bits_s1_entry_pbmt(0), .io_ptw_resp_bits_s1_entry_perm_d(0), .io_ptw_resp_bits_s1_entry_perm_a(0), .io_ptw_resp_bits_s1_entry_perm_g(0), .io_ptw_resp_bits_s1_entry_perm_u(0), .io_ptw_resp_bits_s1_entry_perm_x(0), .io_ptw_resp_bits_s1_entry_perm_w(0), .io_ptw_resp_bits_s1_entry_perm_r(0), .io_ptw_resp_bits_s1_entry_level(0), .io_ptw_resp_bits_s1_entry_v(0), .io_ptw_resp_bits_s1_entry_ppn(0), .io_ptw_resp_bits_s1_addr_low(0), .io_ptw_resp_bits_s1_ppn_low_0(0), .io_ptw_resp_bits_s1_ppn_low_1(0), .io_ptw_resp_bits_s1_ppn_low_2(0), .io_ptw_resp_bits_s1_ppn_low_3(0), .io_ptw_resp_bits_s1_ppn_low_4(0), .io_ptw_resp_bits_s1_ppn_low_5(0), .io_ptw_resp_bits_s1_ppn_low_6(0), .io_ptw_resp_bits_s1_ppn_low_7(0), .io_ptw_resp_bits_s1_valididx_1(0), .io_ptw_resp_bits_s1_valididx_2(0), .io_ptw_resp_bits_s1_valididx_3(0), .io_ptw_resp_bits_s1_valididx_4(0), .io_ptw_resp_bits_s1_valididx_5(0), .io_ptw_resp_bits_s1_valididx_6(0), .io_ptw_resp_bits_s1_valididx_7(0), .io_ptw_resp_bits_s1_pteidx_0(0), .io_ptw_resp_bits_s1_pteidx_1(0), .io_ptw_resp_bits_s1_pteidx_2(0), .io_ptw_resp_bits_s1_pteidx_3(0), .io_ptw_resp_bits_s1_pteidx_4(0), .io_ptw_resp_bits_s1_pteidx_5(0), .io_ptw_resp_bits_s1_pteidx_6(0), .io_ptw_resp_bits_s1_pteidx_7(0), .io_ptw_resp_bits_s1_pf(0), .io_ptw_resp_bits_s1_af(0), .io_ptw_resp_bits_s2_entry_tag(0), .io_ptw_resp_bits_s2_entry_vmid(0), .io_ptw_resp_bits_s2_entry_n(0), .io_ptw_resp_bits_s2_entry_pbmt(0), .io_ptw_resp_bits_s2_entry_ppn(0), .io_ptw_resp_bits_s2_entry_perm_d(0), .io_ptw_resp_bits_s2_entry_perm_a(0), .io_ptw_resp_bits_s2_entry_perm_x(0), .io_ptw_resp_bits_s2_entry_perm_w(0), .io_ptw_resp_bits_s2_entry_perm_r(0), .io_ptw_resp_bits_s2_entry_level(0), .io_ptw_resp_bits_s2_gpf(0), .io_ptw_resp_bits_s2_gaf(0),.clock(clk),.reset(rst),.io_tlb_req_0_valid(req),.io_tlb_req_0_bits_vpn(vpn),
 .io_tlb_req_0_ready(ready),.io_ptw_req_0_ready(accept),.io_ptw_req_0_valid(issue),
 .io_ptw_req_0_bits_vpn(issuevpn),.io_ptw_resp_valid(rv),.io_ptw_resp_bits_s1_valididx_0(1'b1));
 int fires,issued,candidate;
 task automatic tick;
  #2;
  if(!rst && req && ready) fires++;
  if(!rst && issue && accept) begin
    if(issuevpn!=issued*8) $fatal(1,"wrong request %d at issue %d",issuevpn,issued);
    issued++;
  end
  clk=1; #2; clk=0; #2;
 endtask
 initial begin
   if (!$value$plusargs("candidate=%d",candidate)) $fatal;
   for(int stalled=0;stalled<=1;stalled++) begin
    rst=1; req=0; rv=0; accept=!stalled; fires=0; issued=0;
    repeat(2) tick(); rst=0; repeat(2) tick();
    req=1;
    for(int i=0;i<9;i++) begin vpn=i*8; tick(); end
    req=(fires<9); accept=1; repeat(10) tick();
    $display("initial_stall=%d accepted_before_return=%0d queued=%d issued=%0d",stalled,fires,d.counter,issued);
    if (fires!=(candidate?8:9) || d.counter!=8 || issued!=8) $fatal;
    rv=1; tick(); rv=0;
    repeat(10) begin if(fires==9) req=0; tick(); end
    $display("accepted_after_return=%0d issued_after_return=%0d",fires,issued);
    if(fires!=9 || issued!=(candidate?9:8)) $fatal;
   end
   $finish;
 end
endmodule

