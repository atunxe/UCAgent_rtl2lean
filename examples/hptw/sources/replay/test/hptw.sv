module Replay;
bit clock; integer sel;
bit  io_mem_mask;
bit  io_mem_req_ready;
bit  io_req_valid;
bit  io_sfence_valid;
bit  reset;
Stall d(.clock(clock),.io_mem_mask(io_mem_mask),.io_mem_req_ready(io_mem_req_ready),.io_req_valid(io_req_valid),.io_sfence_valid(io_sfence_valid),.reset(reset));
initial begin
if (!$value$plusargs("CASE=%d",sel)) sel=0;
case(sel)
0: begin
$display("case t io_mem_req_valid io_mem_req_ready io_mem_mask io_mem_req_bits_addr");
#2;
#2; $display("p0_goal_hold 0 %h %h %h %h",d.io_mem_req_valid,d.io_mem_req_ready,d.io_mem_mask,d.io_mem_req_bits_addr);
clock=1; #2; clock=0; #1;
reset='h1;
#2; $display("p0_goal_hold 1 %h %h %h %h",d.io_mem_req_valid,d.io_mem_req_ready,d.io_mem_mask,d.io_mem_req_bits_addr);
clock=1; #2; clock=0; #1;
io_req_valid='h1;
reset='h0;
#2; $display("p0_goal_hold 2 %h %h %h %h",d.io_mem_req_valid,d.io_mem_req_ready,d.io_mem_mask,d.io_mem_req_bits_addr);
clock=1; #2; clock=0; #1;
io_req_valid='h0;
#2; $display("p0_goal_hold 3 %h %h %h %h",d.io_mem_req_valid,d.io_mem_req_ready,d.io_mem_mask,d.io_mem_req_bits_addr);
clock=1; #2; clock=0; #1;
#2; $display("p0_goal_hold 4 %h %h %h %h",d.io_mem_req_valid,d.io_mem_req_ready,d.io_mem_mask,d.io_mem_req_bits_addr);
clock=1; #2; clock=0; #1;
io_mem_mask='h1;
#2; $display("p0_goal_hold 5 %h %h %h %h",d.io_mem_req_valid,d.io_mem_req_ready,d.io_mem_mask,d.io_mem_req_bits_addr);
clock=1; #2; clock=0; #1;
end
endcase
$finish; end endmodule
