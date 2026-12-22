module test;
 bit clk,rst,en,rdy;
 logic [4:0] flush;
 logic [37:0] vpn,outvpn;
 logic valid;
 L2TlbPrefetch dut(.clock(clk),.reset(rst),.io_sfence_valid(flush[0]),
  .io_csr_satp_changed(flush[1]),.io_csr_vsatp_changed(flush[2]),
  .io_csr_hgatp_changed(flush[3]),.io_csr_priv_virt_changed(flush[4]),
  .io_in_valid(en),.io_in_bits_vpn(vpn),.io_out_ready(rdy),
  .io_out_valid(valid),.io_out_bits_req_info_vpn(outvpn),.io_csr_vsatp_mode(0), .io_csr_hgatp_mode(0), .io_csr_priv_virt(0));
 task automatic tick(input int v,x,r,f);
   en=v; vpn=x; rdy=r; flush=f; #2; clk=1; #2; clk=0; #2;
 endtask
 task automatic init; rst=1; tick(0,0,0,0); rst=0; endtask
 task automatic expect_vpn(input int n);
   if(!valid || outvpn!=n) $fatal(1,"got v=%b vpn=%h expected=%d",valid,outvpn,n);
 endtask
 int candidate,dups,flushwrites,overwrite;
 initial begin
  if (!$value$plusargs("candidate=%d",candidate)) $fatal;
  for(int i=0;i<8;i++) begin
    init(); tick(1,0,1,0); expect_vpn(8); tick(1,i,1,0); dups+=valid;
    tick(0,0,1,0); if(valid) $fatal;
    init(); tick(1,0,1,0); tick(1,8,1,0); expect_vpn(16);
    tick(1,i,0,0); if(!valid) $fatal; overwrite+=(outvpn!=16);
  end
  for(int i=0;i<5;i++) begin
    init(); tick(1,0,1,0); tick(0,0,1,0);
    tick(1,24,1,0); expect_vpn(32); tick(0,0,1,1<<i);
    if(valid || {dut.old_v_0,dut.old_v_1,dut.old_v_2,dut.old_v_3}!=0) $fatal;
    flushwrites+=(dut.old_index!=1 || dut.old_reqs_1==32);
    tick(1,0,1,0); expect_vpn(8);
  end
  init(); for(int i=0;i<5;i++) begin tick(1,i*8,1,0); expect_vpn((i+1)*8); end
  tick(0,0,1,0); tick(1,0,1,0); expect_vpn(8);
  $display("repeat=%0d/8 stalled_overwrite=%0d/8 flush_write=%0d/5 distinct_and_eviction=pass",dups,overwrite,flushwrites);
  if(dups!=(candidate?0:8)||overwrite!=(candidate?0:8)||flushwrites!=(candidate?0:5)) $fatal;
  $finish;
 end
endmodule

