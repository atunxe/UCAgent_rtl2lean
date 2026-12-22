module Pipeline(input clock, io_wfi_wfiReq, waiting_resp_0,waiting_resp_1,waiting_resp_2,waiting_resp_3,waiting_resp_4,waiting_resp_5,waiting_resp_6,waiting_resp_7,waiting_resp_8,waiting_resp_9,waiting_resp_10,waiting_resp_11,waiting_resp_12,waiting_resp_13,waiting_resp_14,waiting_resp_15, output io_wfi_wfiSafe, input [5:0] _ptw_io_perf_0_value,_ptw_io_perf_1_value,_ptw_io_perf_2_value,_ptw_io_perf_3_value,_ptw_io_perf_4_value,_ptw_io_perf_5_value,_ptw_io_perf_6_value,_ptw_io_perf_7_value,_ptw_io_perf_8_value,_ptw_io_perf_9_value,_ptw_io_perf_10_value,_ptw_io_perf_11_value,_ptw_io_perf_12_value,_ptw_io_perf_13_value,_ptw_io_perf_14_value,_ptw_io_perf_15_value,_ptw_io_perf_16_value,_ptw_io_perf_17_value,_ptw_io_perf_18_value, output [5:0] io_perf_0_value,io_perf_1_value,io_perf_2_value,io_perf_3_value,io_perf_4_value,io_perf_5_value,io_perf_6_value,io_perf_7_value,io_perf_8_value,io_perf_9_value,io_perf_10_value,io_perf_11_value,io_perf_12_value,io_perf_13_value,io_perf_14_value,io_perf_15_value,io_perf_16_value,io_perf_17_value,io_perf_18_value);
wire _wfiReq_delay_io_out;
  DelayN_8 wfiReq_delay (
    .clock  (clock),
    .io_in  (io_wfi_wfiReq),
    .io_out (_wfiReq_delay_io_out)
  );
  DelayN_8 io_wfi_wfiSafe_delay (
    .clock  (clock),
    .io_in
      (_wfiReq_delay_io_out
       & ~(waiting_resp_0 | waiting_resp_1 | waiting_resp_2 | waiting_resp_3
           | waiting_resp_4 | waiting_resp_5 | waiting_resp_6 | waiting_resp_7
           | waiting_resp_8 | waiting_resp_9 | waiting_resp_10 | waiting_resp_11
           | waiting_resp_12 | waiting_resp_13 | waiting_resp_14 | waiting_resp_15)),
    .io_out (io_wfi_wfiSafe)
  );
  reg  [5:0] io_perf_0_value_REG;
  reg  [5:0] io_perf_0_value_REG_1;
  reg  [5:0] io_perf_1_value_REG;
  reg  [5:0] io_perf_1_value_REG_1;
  reg  [5:0] io_perf_2_value_REG;
  reg  [5:0] io_perf_2_value_REG_1;
  reg  [5:0] io_perf_3_value_REG;
  reg  [5:0] io_perf_3_value_REG_1;
  reg  [5:0] io_perf_4_value_REG;
  reg  [5:0] io_perf_4_value_REG_1;
  reg  [5:0] io_perf_5_value_REG;
  reg  [5:0] io_perf_5_value_REG_1;
  reg  [5:0] io_perf_6_value_REG;
  reg  [5:0] io_perf_6_value_REG_1;
  reg  [5:0] io_perf_7_value_REG;
  reg  [5:0] io_perf_7_value_REG_1;
  reg  [5:0] io_perf_8_value_REG;
  reg  [5:0] io_perf_8_value_REG_1;
  reg  [5:0] io_perf_9_value_REG;
  reg  [5:0] io_perf_9_value_REG_1;
  reg  [5:0] io_perf_10_value_REG;
  reg  [5:0] io_perf_10_value_REG_1;
  reg  [5:0] io_perf_11_value_REG;
  reg  [5:0] io_perf_11_value_REG_1;
  reg  [5:0] io_perf_12_value_REG;
  reg  [5:0] io_perf_12_value_REG_1;
  reg  [5:0] io_perf_13_value_REG;
  reg  [5:0] io_perf_13_value_REG_1;
  reg  [5:0] io_perf_14_value_REG;
  reg  [5:0] io_perf_14_value_REG_1;
  reg  [5:0] io_perf_15_value_REG;
  reg  [5:0] io_perf_15_value_REG_1;
  reg  [5:0] io_perf_16_value_REG;
  reg  [5:0] io_perf_16_value_REG_1;
  reg  [5:0] io_perf_17_value_REG;
  reg  [5:0] io_perf_17_value_REG_1;
  reg  [5:0] io_perf_18_value_REG;
  reg  [5:0] io_perf_18_value_REG_1;
  always @(posedge clock) begin
    io_perf_0_value_REG <= _ptw_io_perf_0_value;
    io_perf_0_value_REG_1 <= io_perf_0_value_REG;
    io_perf_1_value_REG <= _ptw_io_perf_1_value;
    io_perf_1_value_REG_1 <= io_perf_1_value_REG;
    io_perf_2_value_REG <= _ptw_io_perf_2_value;
    io_perf_2_value_REG_1 <= io_perf_2_value_REG;
    io_perf_3_value_REG <= _ptw_io_perf_3_value;
    io_perf_3_value_REG_1 <= io_perf_3_value_REG;
    io_perf_4_value_REG <= _ptw_io_perf_4_value;
    io_perf_4_value_REG_1 <= io_perf_4_value_REG;
    io_perf_5_value_REG <= _ptw_io_perf_5_value;
    io_perf_5_value_REG_1 <= io_perf_5_value_REG;
    io_perf_6_value_REG <= _ptw_io_perf_6_value;
    io_perf_6_value_REG_1 <= io_perf_6_value_REG;
    io_perf_7_value_REG <= _ptw_io_perf_7_value;
    io_perf_7_value_REG_1 <= io_perf_7_value_REG;
    io_perf_8_value_REG <= _ptw_io_perf_8_value;
    io_perf_8_value_REG_1 <= io_perf_8_value_REG;
    io_perf_9_value_REG <= _ptw_io_perf_9_value;
    io_perf_9_value_REG_1 <= io_perf_9_value_REG;
    io_perf_10_value_REG <= _ptw_io_perf_10_value;
    io_perf_10_value_REG_1 <= io_perf_10_value_REG;
    io_perf_11_value_REG <= _ptw_io_perf_11_value;
    io_perf_11_value_REG_1 <= io_perf_11_value_REG;
    io_perf_12_value_REG <= _ptw_io_perf_12_value;
    io_perf_12_value_REG_1 <= io_perf_12_value_REG;
    io_perf_13_value_REG <= _ptw_io_perf_13_value;
    io_perf_13_value_REG_1 <= io_perf_13_value_REG;
    io_perf_14_value_REG <= _ptw_io_perf_14_value;
    io_perf_14_value_REG_1 <= io_perf_14_value_REG;
    io_perf_15_value_REG <= _ptw_io_perf_15_value;
    io_perf_15_value_REG_1 <= io_perf_15_value_REG;
    io_perf_16_value_REG <= _ptw_io_perf_16_value;
    io_perf_16_value_REG_1 <= io_perf_16_value_REG;
    io_perf_17_value_REG <= _ptw_io_perf_17_value;
    io_perf_17_value_REG_1 <= io_perf_17_value_REG;
    io_perf_18_value_REG <= _ptw_io_perf_18_value;
    io_perf_18_value_REG_1 <= io_perf_18_value_REG;
  end // always @(posedge)
  assign io_perf_0_value = io_perf_0_value_REG_1;
  assign io_perf_1_value = io_perf_1_value_REG_1;
  assign io_perf_2_value = io_perf_2_value_REG_1;
  assign io_perf_3_value = io_perf_3_value_REG_1;
  assign io_perf_4_value = io_perf_4_value_REG_1;
  assign io_perf_5_value = io_perf_5_value_REG_1;
  assign io_perf_6_value = io_perf_6_value_REG_1;
  assign io_perf_7_value = io_perf_7_value_REG_1;
  assign io_perf_8_value = io_perf_8_value_REG_1;
  assign io_perf_9_value = io_perf_9_value_REG_1;
  assign io_perf_10_value = io_perf_10_value_REG_1;
  assign io_perf_11_value = io_perf_11_value_REG_1;
  assign io_perf_12_value = io_perf_12_value_REG_1;
  assign io_perf_13_value = io_perf_13_value_REG_1;
  assign io_perf_14_value = io_perf_14_value_REG_1;
  assign io_perf_15_value = io_perf_15_value_REG_1;
  assign io_perf_16_value = io_perf_16_value_REG_1;
  assign io_perf_17_value = io_perf_17_value_REG_1;
  assign io_perf_18_value = io_perf_18_value_REG_1;
endmodule
