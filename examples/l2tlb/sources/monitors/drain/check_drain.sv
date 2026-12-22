module Drain(input flush, refill_helper_3, hptw_bypassed,
input [3:0] auto_out_d_bits_source, input [15:0] stale, output write);
wire flush_latch_0=stale[0];
wire flush_latch_1=stale[1];
wire flush_latch_2=stale[2];
wire flush_latch_3=stale[3];
wire flush_latch_4=stale[4];
wire flush_latch_5=stale[5];
wire flush_latch_6=stale[6];
wire flush_latch_7=stale[7];
wire flush_latch_8=stale[8];
wire flush_latch_9=stale[9];
wire flush_latch_10=stale[10];
wire flush_latch_11=stale[11];
wire flush_latch_12=stale[12];
wire flush_latch_13=stale[13];
wire flush_latch_14=stale[14];
wire flush_latch_15=stale[15];
  wire [15:0]       _GEN_17 =
    {{flush_latch_15},
     {flush_latch_14},
     {flush_latch_13},
     {flush_latch_12},
     {flush_latch_11},
     {flush_latch_10},
     {flush_latch_9},
     {flush_latch_8},
     {flush_latch_7},
     {flush_latch_6},
     {flush_latch_5},
     {flush_latch_4},
     {flush_latch_3},
     {flush_latch_2},
     {flush_latch_1},
     {flush_latch_0}};
  wire              refill_valid =
    refill_helper_3 & ~(auto_out_d_bits_source[3]) & ~flush
    & ~_GEN_17[auto_out_d_bits_source]
    & ~(auto_out_d_bits_source == 4'h7 & hptw_bypassed);

assign write=refill_valid;
wire [15:0] destination=16'b1 << auto_out_d_bits_source;
always @* begin
  // description('[FG-RECOVERY/FC-FLUSH/CK-FLUSH-DRAIN] A refill must not target an expired transaction or coincide with cancellation.')
  goal_drop: assert (!write || (!flush && !(|(destination & stale))));
  // description('[FG-RECOVERY/FC-FLUSH/CK-FLUSH-DRAIN] A fresh PTW completion can issue a refill.')
  goal_fresh: cover (auto_out_d_bits_source==6 && refill_helper_3 && write);
  // description('[FG-RECOVERY/FC-FLUSH/CK-FLUSH-DRAIN] An expired PTW completion is dropped after release.')
  goal_stale: cover (auto_out_d_bits_source==6 && refill_helper_3 && !flush && stale[6] && !write);
end
endmodule
