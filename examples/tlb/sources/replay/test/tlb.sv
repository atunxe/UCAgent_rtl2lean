module Replay;
bit clock; integer sel;
bit  issue;
bit  reset;
FenceCase d(.clock(clock),.issue(issue),.reset(reset));
initial begin
if (!$value$plusargs("CASE=%d",sel)) sel=0;
case(sel)
0: begin
$display("case t issue phase miss walk pa primed sent");
#2;
reset='h1;
#2; $display("p0_goal_global 0 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
reset='h0;
#2; $display("p0_goal_global 1 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
#2; $display("p0_goal_global 2 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
#2; $display("p0_goal_global 3 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
#2; $display("p0_goal_global 4 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
#2; $display("p0_goal_global 5 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
#2; $display("p0_goal_global 6 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
issue='h1;
#2; $display("p0_goal_global 7 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
issue='h0;
#2; $display("p0_goal_global 8 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
#2; $display("p0_goal_global 9 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
#2; $display("p0_goal_global 10 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
#2; $display("p0_goal_global 11 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
end
1: begin
$display("case t issue phase miss walk pa primed sent");
#2;
reset='h1;
#2; $display("no_hfence 0 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
reset='h0;
#2; $display("no_hfence 1 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
#2; $display("no_hfence 2 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
#2; $display("no_hfence 3 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
#2; $display("no_hfence 4 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
#2; $display("no_hfence 5 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
#2; $display("no_hfence 6 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
#2; $display("no_hfence 7 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
#2; $display("no_hfence 8 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
#2; $display("no_hfence 9 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
#2; $display("no_hfence 10 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
#2; $display("no_hfence 11 %h %h %h %h %h %h %h",d.issue,d.phase,d.miss,d.walk,d.pa,d.primed,d.sent);
clock=1; #2; clock=0; #1;
end
endcase
$finish; end endmodule
