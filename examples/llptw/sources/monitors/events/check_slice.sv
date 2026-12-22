module Slice(input clock,input [3:0] state_0,input [3:0] state_1,input [3:0] state_2,input [3:0] state_3,input [3:0] state_4,input [3:0] state_5,input io_in_valid,input io_mem_req_ready,input io_mem_req_valid_0,input io_mem_req_mask_0,input io_out_ready);
  wire             is_waiting_0 = state_0 == 4'h5;
  wire             is_waiting_1 = state_1 == 4'h5;
  wire             is_waiting_2 = state_2 == 4'h5;
  wire             is_waiting_3 = state_3 == 4'h5;
  wire             is_waiting_4 = state_4 == 4'h5;
  wire             is_waiting_5 = state_5 == 4'h5;
  wire             is_having_0 = state_0 == 4'h6;
  wire             is_having_1 = state_1 == 4'h6;
  wire             is_having_2 = state_2 == 4'h6;
  wire             is_having_3 = state_3 == 4'h6;
  wire             is_having_4 = state_4 == 4'h6;
  wire             is_having_5 = state_5 == 4'h6;
  wire             _enq_ptr_T = ~(|state_1) | ~(|state_2);
  wire             io_in_ready_0 =
    ~(|state_0) | _enq_ptr_T | ~(|state_3) | ~(|state_4) | ~(|state_5);
  wire             _io_out_valid_T_1 = is_having_1 | is_having_2;
  wire             perfEvents_0_2 = io_in_ready_0 & io_in_valid;
  wire             io_out_valid_0 =
    is_having_0 | _io_out_valid_T_1 | is_having_3 | is_having_4 | is_having_5;
  reg              io_perf_0_value_REG;
  reg              io_perf_0_value_REG_1;
  reg              io_perf_1_value_REG;
  reg              io_perf_1_value_REG_1;
  reg              io_perf_2_value_REG;
  reg              io_perf_2_value_REG_1;
  reg  [2:0]       io_perf_3_value_REG;
  reg  [2:0]       io_perf_3_value_REG_1;
  always @(posedge clock) begin
    io_perf_0_value_REG <= perfEvents_0_2;
    io_perf_0_value_REG_1 <= io_perf_0_value_REG;
    io_perf_1_value_REG <= io_in_valid & ~io_in_ready_0;
    io_perf_1_value_REG_1 <= io_perf_1_value_REG;
    io_perf_2_value_REG <= io_mem_req_ready & io_mem_req_valid_0;
    io_perf_2_value_REG_1 <= io_perf_2_value_REG;
    io_perf_3_value_REG <=
      3'({1'h0,
          2'({1'h0, is_waiting_0} + 2'({1'h0, is_waiting_1} + {1'h0, is_waiting_2}))}
         + {1'h0,
            2'({1'h0, is_waiting_3} + 2'({1'h0, is_waiting_4} + {1'h0, is_waiting_5}))});
    io_perf_3_value_REG_1 <= io_perf_3_value_REG;
  end // always @(posedge)
  wire [5:0] io_perf_0_value = {5'h0, io_perf_0_value_REG_1};
  wire [5:0] io_perf_1_value = {5'h0, io_perf_1_value_REG_1};
  wire [5:0] io_perf_2_value = {5'h0, io_perf_2_value_REG_1};
  wire [5:0] io_perf_3_value = {3'h0, io_perf_3_value_REG_1};
always @* begin
 // description('[FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY] Full slots and mask during valid wait.')
 goal_blocked: cover (io_in_valid && !io_in_ready_0 && io_mem_req_mask_0);
 // description('[FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY] Concurrent enqueue and result consumption.')
 goal_overlap: cover (perfEvents_0_2 && io_out_valid_0 && io_out_ready);
 // description('[FG-CONFIG/FC-CONFIG/CK-PERF-OBS] Performance event 0 after two edges.')
 goal_perf0: cover (io_perf_0_value == 1);
 // description('[FG-CONFIG/FC-CONFIG/CK-PERF-OBS] Performance event 1 after two edges.')
 goal_perf1: cover (io_perf_1_value == 1);
 // description('[FG-CONFIG/FC-CONFIG/CK-PERF-OBS] Performance event 2 after two edges.')
 goal_perf2: cover (io_perf_2_value == 1);
 // description('[FG-CONFIG/FC-CONFIG/CK-PERF-OBS] Performance event 3 after two edges.')
 goal_perf3: cover (io_perf_3_value == 1);
end
endmodule
