module BitmapSelect(input clock, input wakeup_stall,
 input [2:0] state_0,state_1,state_2,state_3,state_4,state_5,state_6,state_7,
 output io_req_ready, output io_resp_valid, output [2:0] selected);
wire io_resp_valid_0;
  wire             is_emptys_2 = state_2 == 3'h0;
  wire             is_emptys_4 = state_4 == 3'h0;
  wire             is_emptys_6 = state_6 == 3'h0;
  wire             is_having_2 = state_2 == 3'h6;
  wire             is_having_4 = state_4 == 3'h6;
  wire             is_having_6 = state_6 == 3'h6;
  wire             _enq_ptr_T = ~(|state_0) | state_1 == 3'h0;
  wire             _enq_ptr_T_2 = is_emptys_2 | state_3 == 3'h0;
  wire             _enq_ptr_T_6 = is_emptys_4 | state_5 == 3'h0;
  wire             io_req_ready_0 =
    _enq_ptr_T | _enq_ptr_T_2 | _enq_ptr_T_6 | is_emptys_6 | state_7 == 3'h0;
  wire [2:0]       enq_ptr =
    _enq_ptr_T | _enq_ptr_T_2
      ? {1'h0, _enq_ptr_T ? {1'h0, |state_0} : {1'h1, ~is_emptys_2}}
      : _enq_ptr_T_6 ? {2'h2, ~is_emptys_4} : {2'h3, ~is_emptys_6};
  wire             _io_resp_valid_T_1 = state_0 == 3'h6 | state_1 == 3'h6;
  wire             _io_resp_valid_T_3 = is_having_2 | state_3 == 3'h6;
  wire             _io_resp_valid_T_7 = is_having_4 | state_5 == 3'h6;
  wire [2:0]       mem_ptr =
    _io_resp_valid_T_1 | _io_resp_valid_T_3
      ? {1'h0, _io_resp_valid_T_1 ? {1'h0, state_0 != 3'h6} : {1'h1, ~is_having_2}}
      : _io_resp_valid_T_7 ? {2'h2, ~is_having_4} : {2'h3, ~is_having_6};
  assign io_resp_valid_0 =
    (_io_resp_valid_T_1 | _io_resp_valid_T_3 | _io_resp_valid_T_7 | is_having_6
     | state_7 == 3'h6) & ~wakeup_stall;
  assign io_req_ready = io_req_ready_0;
  assign io_resp_valid = io_resp_valid_0;

assign selected = mem_ptr;
endmodule
