module Slice(input [3:0] state_0,input [3:0] state_1,input [3:0] state_2,input [3:0] state_3,input [3:0] state_4,input [3:0] state_5);
  wire             is_having_0 = state_0 == 4'h6;
  wire             is_having_1 = state_1 == 4'h6;
  wire             is_having_2 = state_2 == 4'h6;
  wire             is_having_3 = state_3 == 4'h6;
  wire             is_having_4 = state_4 == 4'h6;
  wire             is_having_5 = state_5 == 4'h6;
  wire             is_cache_0 = state_0 == 4'h9;
  wire             is_cache_1 = state_1 == 4'h9;
  wire             is_cache_2 = state_2 == 4'h9;
  wire             is_cache_3 = state_3 == 4'h9;
  wire             is_cache_4 = state_4 == 4'h9;
  wire             is_cache_5 = state_5 == 4'h9;
  wire             _enq_ptr_T = ~(|state_1) | ~(|state_2);
  wire             io_in_ready_0 =
    ~(|state_0) | _enq_ptr_T | ~(|state_3) | ~(|state_4) | ~(|state_5);
  wire [2:0]       enq_ptr =
    ~(|state_0) | _enq_ptr_T
      ? {1'h0, (|state_0) ? ((|state_1) ? 2'h2 : 2'h1) : 2'h0}
      : (|state_3) ? {2'h2, |state_4} : 3'h3;
  wire             _io_out_valid_T_1 = is_having_1 | is_having_2;
  wire [2:0]       mem_ptr =
    is_having_0 | _io_out_valid_T_1
      ? {1'h0, is_having_0 ? 2'h0 : is_having_1 ? 2'h1 : 2'h2}
      : is_having_3 ? 3'h3 : {2'h2, ~is_having_4};
  wire             io_out_valid_0 =
    is_having_0 | _io_out_valid_T_1 | is_having_3 | is_having_4 | is_having_5;
  wire [5:0]       _io_cache_valid_T =
    {is_cache_0, is_cache_1, is_cache_2, is_cache_3, is_cache_4, is_cache_5};
  wire io_in_ready = io_in_ready_0;
  wire io_out_valid = io_out_valid_0;
  wire io_cache_valid = |_io_cache_valid_T;
always @* begin
 // description('[FG-API/FC-INPUT-CONTRACT/CK-BACKPRESSURE] Ready iff a slot is free.')
 goal_full: assert (io_in_ready == (state_0 == 0 || state_1 == 0 || state_2 == 0 || state_3 == 0 || state_4 == 0 || state_5 == 0));
 // description('[FG-CORE/FC-BEHAVIOR/CK-OUT-HANDSHAKE] Result presence only.')
 goal_presence: assert (io_out_valid == (state_0 == 6 || state_1 == 6 || state_2 == 6 || state_3 == 6 || state_4 == 6 || state_5 == 6));
 // description('[FG-CORE/FC-BEHAVIOR/CK-CACHE] Notification presence only.')
 goal_notice: assert (io_cache_valid == (state_0 == 9 || state_1 == 9 || state_2 == 9 || state_3 == 9 || state_4 == 9 || state_5 == 9));
end
endmodule
