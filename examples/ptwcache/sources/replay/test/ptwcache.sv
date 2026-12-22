module Replay;
bit clock; integer sel;
bit  fence;
bit  fill;
bit  req;
bit  reset;
bit  take;
bit  wake;
Control d(.clock(clock),.fence(fence),.fill(fill),.req(req),.reset(reset),.take(take),.wake(wake));
initial begin
if (!$value$plusargs("CASE=%d",sel)) sel=0;
case(sel)
0: begin
$display("case t req ready take fence resp stalls");
#2;
reset='h1;
#2; $display("p2_goal_overlap 0 %h %h %h %h %h %h",d.req,d.ready,d.take,d.fence,d.resp,d.stalls);
clock=1; #2; clock=0; #1;
req='h1;
reset='h0;
take='h1;
#2; $display("p2_goal_overlap 1 %h %h %h %h %h %h",d.req,d.ready,d.take,d.fence,d.resp,d.stalls);
clock=1; #2; clock=0; #1;
req='h0;
#2; $display("p2_goal_overlap 2 %h %h %h %h %h %h",d.req,d.ready,d.take,d.fence,d.resp,d.stalls);
clock=1; #2; clock=0; #1;
#2; $display("p2_goal_overlap 3 %h %h %h %h %h %h",d.req,d.ready,d.take,d.fence,d.resp,d.stalls);
clock=1; #2; clock=0; #1;
req='h1;
#2; $display("p2_goal_overlap 4 %h %h %h %h %h %h",d.req,d.ready,d.take,d.fence,d.resp,d.stalls);
clock=1; #2; clock=0; #1;
end
1: begin
$display("case t req ready take fence resp stalls");
#2;
reset='h1;
#2; $display("p4_goal_cancel 0 %h %h %h %h %h %h",d.req,d.ready,d.take,d.fence,d.resp,d.stalls);
clock=1; #2; clock=0; #1;
req='h1;
reset='h0;
take='h1;
#2; $display("p4_goal_cancel 1 %h %h %h %h %h %h",d.req,d.ready,d.take,d.fence,d.resp,d.stalls);
clock=1; #2; clock=0; #1;
req='h0;
#2; $display("p4_goal_cancel 2 %h %h %h %h %h %h",d.req,d.ready,d.take,d.fence,d.resp,d.stalls);
clock=1; #2; clock=0; #1;
#2; $display("p4_goal_cancel 3 %h %h %h %h %h %h",d.req,d.ready,d.take,d.fence,d.resp,d.stalls);
clock=1; #2; clock=0; #1;
fence='h1;
#2; $display("p4_goal_cancel 4 %h %h %h %h %h %h",d.req,d.ready,d.take,d.fence,d.resp,d.stalls);
clock=1; #2; clock=0; #1;
end
2: begin
$display("case t req ready take fence resp stalls");
#2;
reset='h1;
#2; $display("p5_goal_admit 0 %h %h %h %h %h %h",d.req,d.ready,d.take,d.fence,d.resp,d.stalls);
clock=1; #2; clock=0; #1;
fence='h1;
req='h1;
reset='h0;
take='h1;
#2; $display("p5_goal_admit 1 %h %h %h %h %h %h",d.req,d.ready,d.take,d.fence,d.resp,d.stalls);
clock=1; #2; clock=0; #1;
end
3: begin
$display("case t req ready take fence resp stalls");
#2;
reset='h1;
#2; $display("p7_goal_count 0 %h %h %h %h %h %h",d.req,d.ready,d.take,d.fence,d.resp,d.stalls);
clock=1; #2; clock=0; #1;
fill='h1;
req='h1;
reset='h0;
take='h1;
#2; $display("p7_goal_count 1 %h %h %h %h %h %h",d.req,d.ready,d.take,d.fence,d.resp,d.stalls);
clock=1; #2; clock=0; #1;
fill='h0;
#2; $display("p7_goal_count 2 %h %h %h %h %h %h",d.req,d.ready,d.take,d.fence,d.resp,d.stalls);
clock=1; #2; clock=0; #1;
req='h0;
#2; $display("p7_goal_count 3 %h %h %h %h %h %h",d.req,d.ready,d.take,d.fence,d.resp,d.stalls);
clock=1; #2; clock=0; #1;
#2; $display("p7_goal_count 4 %h %h %h %h %h %h",d.req,d.ready,d.take,d.fence,d.resp,d.stalls);
clock=1; #2; clock=0; #1;
end
endcase
$finish; end endmodule
