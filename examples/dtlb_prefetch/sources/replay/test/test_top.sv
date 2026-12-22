module test_top;
`include "signals.svh"
TLB_3 dut(.*);
wire [1:0] local_pbmt;
TlbAccessCheck leaf(.io_in_info_s2xlate(2'd3),.io_in_info_mode(2'd1),.io_in_info_translateEnable(1'b1),
 .io_in_perm_a(1'b1),.io_in_perm_r(1'b1),.io_in_perm_v(1'b1),.io_in_gPerm_a(1'b1),.io_in_gPerm_r(1'b1),
 .io_in_pbmt(2'd1),.io_in_gPbmt(2'd2),.io_out_pbmt(local_pbmt),`include "zeros.svh"
);
integer n=0;
task automatic tick;
  #2; clock=1; #2; clock=0; #2;
  $display("%0d reset=%b req=%b fence=%b delayed=%b redirect=%b ret=%b resp=%b miss=%b ptw=%b vpn=%h stage=%d gpa=%b pa=%h type=%d faults=%b%b%b",n,reset,io_requestor_0_req_valid,io_sfence_valid,dut._sfence_delay_io_out_valid,io_redirect_valid,io_ptw_resp_valid,io_requestor_0_resp_valid,io_requestor_0_resp_bits_miss,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_ptw_req_0_bits_s2xlate,io_ptw_req_0_bits_getGpa,io_requestor_0_resp_bits_paddr_0,io_requestor_0_resp_bits_pbmt_0,io_requestor_0_resp_bits_excp_0_af_ld,io_requestor_0_resp_bits_excp_0_pf_ld,io_requestor_0_resp_bits_excp_0_gpf_ld);
  if ({io_requestor_2_resp_valid,io_requestor_1_resp_valid,io_requestor_0_resp_valid} !== (reset ? 3'b0 : {io_requestor_2_req_valid,io_requestor_1_req_valid,io_requestor_0_req_valid})) $fatal;
  n++;
endtask
task automatic issue;
  io_requestor_0_req_valid=1; tick(); io_requestor_0_req_valid=0;
endtask
task automatic setup(input integer stage);
  reset=1;io_csr_priv_dmode=1;io_csr_priv_virt=stage>0;
  io_csr_satp_mode=stage==0 ? 8:0;io_csr_vsatp_mode=(stage>0 && stage[0]) ? 8:0;
  io_csr_hgatp_mode=stage>=2 ? 8:0;io_ptw_resp_bits_s2xlate=stage[1:0];
  repeat(3) tick();reset=0;tick();
endtask
initial begin
  $dumpfile("top.vcd");$dumpvars(1,test_top);
  io_requestor_0_req_bits_vaddr=50'h345;io_requestor_0_req_bits_isPrefetch=1;
  io_ptw_resp_bits_s1_entry_v=1;io_ptw_resp_bits_s1_valididx_0=1;io_ptw_resp_bits_s1_pteidx_0=1;
  io_ptw_resp_bits_s1_entry_perm_r=1;io_ptw_resp_bits_s1_entry_perm_a=1;
  io_ptw_resp_bits_s2_entry_perm_r=1;io_ptw_resp_bits_s2_entry_perm_a=1;
  io_ptw_resp_bits_s1_entry_pbmt=1;io_ptw_resp_bits_s2_entry_pbmt=2;
  io_ptw_resp_bits_s2_entry_ppn=38'h123;
  setup(-1); $display("leaf stage=3 S1=1 S2=2 got=%d expected=2",local_pbmt);
  io_requestor_1_req_valid=1;io_requestor_2_req_valid=1;issue();
  if(io_requestor_0_resp_bits_paddr_0!=48'h345 || io_requestor_0_resp_bits_miss) $fatal;
  io_requestor_1_req_valid=0;io_requestor_2_req_valid=0;
  for(integer i=0;i<4;i++) begin
    setup(i);issue();
    if(!io_requestor_0_resp_bits_miss || !io_ptw_req_0_valid || io_ptw_req_0_bits_vpn!=0 || io_ptw_req_0_bits_s2xlate!=i[1:0]) $fatal;
    tick();
  end
  io_ptw_resp_valid=1;issue();io_ptw_resp_valid=0;tick();tick();issue();
  io_sfence_valid=1;tick();io_sfence_valid=0;repeat(3) tick();issue();
  io_sfence_valid=1;tick();io_sfence_valid=0;tick();
  io_redirect_valid=1;io_ptw_resp_valid=1;tick();io_redirect_valid=0;io_ptw_resp_valid=0;
  tick();tick();issue();reset=1;tick();reset=0;tick();issue();
  $finish;
end
endmodule
