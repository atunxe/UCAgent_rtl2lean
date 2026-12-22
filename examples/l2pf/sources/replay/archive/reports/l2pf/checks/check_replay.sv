module tb;
 bit clock,reset,io_sfence_valid,io_csr_satp_changed,io_csr_vsatp_changed,io_csr_hgatp_changed,io_csr_priv_virt_changed,io_csr_priv_virt,io_in_valid,io_out_ready;
 bit [3:0] io_csr_vsatp_mode,io_csr_hgatp_mode;
 bit [37:0] io_in_bits_vpn;
 wire io_out_valid;
 wire [37:0] io_out_bits_req_info_vpn;
 wire [1:0] io_out_bits_req_info_s2xlate;
 L2TlbPrefetch dut(.*);
 wire [3:0] hist={dut.old_v_3,dut.old_v_2,dut.old_v_1,dut.old_v_0};
 int t;
 task automatic tick(input bit [37:0] vpn,input bit en,ready,rst,input bit [4:0] f);
  io_in_bits_vpn=vpn; io_in_valid=en; io_out_ready=ready; reset=rst;
  {io_csr_priv_virt_changed,io_csr_hgatp_changed,io_csr_vsatp_changed,io_csr_satp_changed,io_sfence_valid}=f;
  #2;
  $display("t=%0d reset=%b in=%b vpn=%h ready=%b flush=%b valid=%b payload=%h ptr=%d hist=%b slot0=%h",t,rst,en,vpn,ready,f,io_out_valid,io_out_bits_req_info_vpn,dut.old_index,hist,dut.old_reqs_0);
  if(rst && {io_out_valid,hist,dut.old_index}!==0) $fatal(1,"async reset");
  clock=1; #2; clock=0; #2;
  if(f!=0 && {io_out_valid,hist}!==0) $fatal(1,"flush");
  if(en && io_out_bits_req_info_vpn!==((vpn+38'd8)&~38'd7)) $fatal(1,"candidate");
  t++;
 endtask
 initial begin
  $dumpfile("replay.vcd"); $dumpvars(0,tb);
  tick(0,0,0,1,0); tick('1,1,0,0,0); tick(0,0,0,0,0); tick(0,0,0,0,0);
  tick(0,1,1,0,0); tick(8,1,1,0,0); tick(16,1,1,0,0); tick(0,0,1,0,0);
  if(hist!=15 || dut.old_index!=0 || dut.old_reqs_0!=0) $fatal(1,"fill");
  tick('1,1,0,0,0); if(io_out_valid) $fatal(1,"duplicate");
  tick(24,1,0,0,0); tick(0,0,1,0,1); tick(0,0,0,0,0);
  if(dut.old_index!=1 || dut.old_reqs_0!=32) $fatal(1,"mismatch with conflict witness");
  $display("REPRODUCED: pointer 0->1, slot0 0->32, valid flags clear");
  for(int j=0;j<5;j++) begin
    tick(0,0,0,1,0); tick(0,0,0,0,0); tick(8,1,0,0,0); tick(24,1,0,0,0);
    if(!io_out_valid || io_out_bits_req_info_vpn!=32) $fatal(1,"stall overwrite");
    tick(16,1,1,0,5'b1<<j); if(dut.old_index!=1 || dut.old_reqs_0!=32) $fatal(1,"flush overlap");
    tick(24,1,0,0,0); if(!io_out_valid) $fatal(1,"reissue");
    tick(32,1,1,0,0); if(hist==0 || !io_out_valid) $fatal(1,"before reset");
  end
  for(int j=0;j<512;j++) begin
   {io_csr_priv_virt,io_csr_hgatp_mode,io_csr_vsatp_mode}=j[8:0]; #1;
   if(io_out_bits_req_info_s2xlate!==(j[8]?{|j[7:4],|j[3:0]}:2'b00)) $fatal(1,"mode");
  end
  tick(0,0,0,1,0); tick(0,0,0,0,0);
  $display("PASS: five flush sources, reset, stall overwrite, reissue and 512 mode inputs"); $finish;
 end
endmodule
