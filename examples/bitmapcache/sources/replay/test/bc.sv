module TB;
  logic         clock;
  logic         reset;
  logic         io_sfence_valid;
  logic         io_csr_satp_changed;
  logic         io_csr_vsatp_changed;
  logic         io_csr_hgatp_changed;
  logic         io_csr_mbmc_BCLEAR;
  logic         io_csr_priv_virt_changed;
  wire        io_req_ready;
  logic         io_req_valid;
  logic  [7:0]  io_req_bits_order;
  logic  [35:0] io_req_bits_tag;
  logic         io_resp_ready;
  wire        io_resp_valid;
  wire        io_resp_bits_hit;
  wire        io_resp_bits_cfs_0;
  wire        io_resp_bits_cfs_1;
  wire        io_resp_bits_cfs_2;
  wire        io_resp_bits_cfs_3;
  wire        io_resp_bits_cfs_4;
  wire        io_resp_bits_cfs_5;
  wire        io_resp_bits_cfs_6;
  wire        io_resp_bits_cfs_7;
  wire [7:0]  io_resp_bits_order;
  logic         io_refill_valid;
  logic  [35:0] io_refill_bits_tag;
  logic  [63:0] io_refill_bits_data;
  logic  [5:0]  boreChildrenBd_bore_array;
  logic         boreChildrenBd_bore_all;
  logic         boreChildrenBd_bore_req;
  wire        boreChildrenBd_bore_ack;
  logic         boreChildrenBd_bore_writeen;
  logic  [1:0]  boreChildrenBd_bore_be;
  logic  [5:0]  boreChildrenBd_bore_addr;
  logic  [89:0] boreChildrenBd_bore_indata;
  logic         boreChildrenBd_bore_readen;
  logic  [5:0]  boreChildrenBd_bore_addr_rd;
  wire [89:0] boreChildrenBd_bore_outdata;
  logic         sigFromSrams_bore_ram_hold;
  logic         sigFromSrams_bore_ram_bypass;
  logic         sigFromSrams_bore_ram_bp_clken;
  logic         sigFromSrams_bore_ram_aux_clk;
  logic         sigFromSrams_bore_ram_aux_ckbp;
  logic         sigFromSrams_bore_ram_mcp_hold;
  logic         sigFromSrams_bore_cgen;
  logic         sigFromSrams_bore_1_ram_hold;
  logic         sigFromSrams_bore_1_ram_bypass;
  logic         sigFromSrams_bore_1_ram_bp_clken;
  logic         sigFromSrams_bore_1_ram_aux_clk;
  logic         sigFromSrams_bore_1_ram_aux_ckbp;
  logic         sigFromSrams_bore_1_ram_mcp_hold;
  logic         sigFromSrams_bore_1_cgen;
  logic         sigFromSrams_bore_2_ram_hold;
  logic         sigFromSrams_bore_2_ram_bypass;
  logic         sigFromSrams_bore_2_ram_bp_clken;
  logic         sigFromSrams_bore_2_ram_aux_clk;
  logic         sigFromSrams_bore_2_ram_aux_ckbp;
  logic         sigFromSrams_bore_2_ram_mcp_hold;
  logic         sigFromSrams_bore_2_cgen;
  logic         sigFromSrams_bore_3_ram_hold;
  logic         sigFromSrams_bore_3_ram_bypass;
  logic         sigFromSrams_bore_3_ram_bp_clken;
  logic         sigFromSrams_bore_3_ram_aux_clk;
  logic         sigFromSrams_bore_3_ram_aux_ckbp;
  logic         sigFromSrams_bore_3_ram_mcp_hold;
  logic         sigFromSrams_bore_3_cgen;
  logic         cg_bore_cgen
;
BitmapCache dut(.*);
wire [7:0] cfs={io_resp_bits_cfs_7,io_resp_bits_cfs_6,io_resp_bits_cfs_5,io_resp_bits_cfs_4,io_resp_bits_cfs_3,io_resp_bits_cfs_2,io_resp_bits_cfs_1,io_resp_bits_cfs_0};
int t=0;
logic [7:0] seqno=0;
task automatic tick;
  logic gate;
  #3;
  assert(io_req_ready == (!io_refill_valid && (!io_resp_valid || io_resp_ready)));
  gate=cg_bore_cgen || boreChildrenBd_bore_req || (io_req_ready && io_req_valid) || (io_refill_valid && !io_sfence_valid);
  clock=1; #2;
  assert(dut._ClockGate_Q==gate);
  $display("t=%0d reset=%b flush=%b clear=%b fill=%b req=%b rr=%b gate=%b bcv=%h plru=%b valid=%b hit=%b cfs=%h order=%h ack=%b",t,reset,io_sfence_valid,io_csr_mbmc_BCLEAR,io_refill_valid,io_req_valid,io_resp_ready,gate,dut.bcv[3:0],dut.state_vec_0,io_resp_valid,io_resp_bits_hit,cfs,io_resp_bits_order,boreChildrenBd_bore_ack);
  clock=0; #2; t++;
endtask
task automatic rst;
  reset=1; #1; assert(!io_resp_valid && !dut.bcv && !dut.state_vec_0); tick(); reset=0; tick(); assert(!io_resp_valid);
endtask
task automatic fill(input int tagno,input logic [63:0] data,input int way);
  io_refill_bits_tag=36'(tagno)<<11; io_refill_bits_data=data;io_refill_valid=1; #1;
  assert(dut.bc_victimWay==way[1:0]);tick();io_refill_valid=0;
endtask
task automatic sendreq(input int tagno,input int lane);
  seqno++; io_req_bits_order=seqno;io_req_bits_tag=(36'(tagno)<<11) | (36'(lane)<<3);io_req_valid=1; #1;
  assert(io_req_ready);tick();io_req_valid=0;
endtask
task automatic query(input int tagno,input int lane,input bit hit,input logic [7:0] expected);
  sendreq(tagno,lane);tick();assert(io_resp_valid && io_resp_bits_order==seqno && io_resp_bits_hit==hit);
  if(hit) assert(cfs==expected);tick();assert(!io_resp_valid);
endtask
task automatic mb(input int idx,input bit broad,input logic [89:0] pattern);
  boreChildrenBd_bore_array=6'h28+idx[5:0];boreChildrenBd_bore_all=broad;boreChildrenBd_bore_be=3;
  boreChildrenBd_bore_req=1;boreChildrenBd_bore_writeen=1;boreChildrenBd_bore_indata=pattern;
  tick();assert(boreChildrenBd_bore_ack);tick();boreChildrenBd_bore_writeen=0;boreChildrenBd_bore_readen=1;
  repeat(4) tick();assert(boreChildrenBd_bore_outdata==pattern);
  boreChildrenBd_bore_readen=0;boreChildrenBd_bore_all=0;boreChildrenBd_bore_req=0;tick();tick();assert(!boreChildrenBd_bore_ack);
endtask
initial begin
  $dumpfile("replay.vcd");$dumpvars(0,TB);clock=0;io_resp_ready=1;#2;rst();query(1,0,0,0);
  for(int w=0;w<4;w++) begin
    fill(w+1,64'h0706050403020100+64'h1010101010101010*w,w);
    assert(dut.bcv[3:0]==((1<<(w+1))-1));
  end
  for(int w=0;w<4;w++) for(int j=0;j<8;j++) query(w+1,j,1,8'(16*w+j));
  fill(5,64'h55,0);query(1,0,0,0);query(5,0,1,8'h55);
  sendreq(5,0);sendreq(2,1);io_resp_ready=0;
  repeat(3) begin tick();assert(io_resp_valid && io_resp_bits_order==seqno-1 && cfs==8'h55 && !io_req_ready);end
  io_resp_ready=1;tick();assert(io_resp_valid && io_resp_bits_order==seqno && cfs==8'h11);tick();
  sendreq(5,0);io_sfence_valid=1;tick();io_sfence_valid=0;tick();assert(!io_resp_valid);
  sendreq(5,0);tick();assert(io_resp_valid);io_resp_ready=0;io_sfence_valid=1;tick();assert(!io_resp_valid);io_sfence_valid=0;io_resp_ready=1;tick();assert(!io_resp_valid);
  cg_bore_cgen=1;tick();cg_bore_cgen=0;
  rst();fill(6,64'ha5,0);query(6,0,1,8'ha5);
  io_csr_mbmc_BCLEAR=1;tick();io_csr_mbmc_BCLEAR=0;query(6,0,0,0);
  io_sfence_valid=1;fill(7,64'h77,0);io_sfence_valid=0;
  $display("PROBE stale line after BCLEAR then flush+refill");sendreq(6,0);tick();assert(io_resp_valid && io_resp_bits_order==seqno);
  $display("STALE_HIT=%b",io_resp_bits_hit);tick();assert(!io_resp_valid);query(7,0,0,0);
  io_csr_mbmc_BCLEAR=1;fill(8,64'h88,int'(dut.bcv[0]));io_csr_mbmc_BCLEAR=0;query(8,0,0,0);fill(8,64'h88,0);query(8,0,1,8'h88);
  mb(0,0,90'h2468);$display("PROBE MBIST writes low data of live line");query(8,0,1,8'h34);
  for(int i=1;i<4;i++) mb(i,0,90'h1234+i);
  mb(0,1,90'h4321);rst();query(8,0,0,0);
  $display("DONE cycles=%0d",t);$finish;
end
endmodule
