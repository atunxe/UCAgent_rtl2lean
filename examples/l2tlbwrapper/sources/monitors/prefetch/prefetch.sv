module Prefetch(input clock,reset,sf,cs,cv,ch,cp,virt,valid,ready,input [3:0] vs,hg,input [37:0] vpn,output offer,output [37:0] addr,output [1:0] mode);
  L2TlbPrefetch dut(clock,reset,sf,cs,vs,cv,hg,ch,virt,cp,valid,vpn,ready,offer,addr,mode);
  wire cancel=reset|sf|cs|cv|ch|cp;
  reg [3:0] used=0;
  reg [34:0] a,b,c,d;
  wire [34:0] line_id=addr[37:3];
  wire duplicate=(used[0] && a==line_id)||(used[1] && b==line_id)||(used[2] && c==line_id)||(used[3] && d==line_id);
  always @(posedge clock) begin
    if(cancel) used<=0;
    else if(offer && ready) begin
      {d,c,b,a}<={c,b,a,line_id}; used<={used[2:0],1'b1};
      // description('[FG-RECOVERY/FC-CONFIG/CK-PREFETCH-HISTORY] Accepted line differs from the previous four transfers.')
      goal_unique: assert(!duplicate);
      // description('[FG-RECOVERY/FC-CONFIG/CK-PREFETCH-HISTORY] Accept a fourth distinct line.')
      goal_fill: cover(used==7 && !duplicate && a!=b && b!=c && a!=c);
    end
  end
endmodule
