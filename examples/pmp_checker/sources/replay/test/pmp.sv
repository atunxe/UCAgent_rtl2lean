module Replay;
  bit [3:0] s;
  bit [2:0] cmd;
  Monitor mon(.*);
  task automatic sample(input bit [3:0] id, input bit [2:0] op);
    bit [4:0] expected;
    s=id; cmd=op; #1;
    expected=(id==2 || id==8 || id==11) ? {op inside {0,4,7},op inside {1,5},op inside {2,6,7},2'b10} : 5'd1;
    $display("s=%d cmd=%d addr=%h pmp_a=%b mask=%h hit=%b resp=%b expected=%b",s,cmd,mon.dut.io_req_bits_addr,mon.dut.io_check_env_pmp_0_cfg_a,mon.dut.io_check_env_pmp_0_mask,mon.dut.res_pmp_is_match,mon.response,expected);
    if(mon.response !== expected) $fatal;
    if(id<2 && !mon.dut.res_pmp_is_match) $fatal;
  endtask
  initial begin
    sample(0,0); sample(11,0); sample(1,0); sample(11,0);
    for(int i=2;i<6;i++) sample(i[3:0],0);
    sample(6,7);
    for(int i=7;i<12;i++) for(int j=0;j<8;j++) sample(i[3:0],j[2:0]);
    $finish;
  end
endmodule
