module Slice(input [3:0] state_0,input [3:0] state_1,input [3:0] state_2,input [3:0] state_3,input [3:0] state_4,input [3:0] state_5,input io_csr_mbmc_BME,input io_csr_mbmc_CMODE,input entries_0_af,input entries_0_cf,input entries_1_af,input entries_1_cf,input entries_2_af,input entries_2_cf,input entries_3_af,input entries_3_cf,input entries_4_af,input entries_4_cf,input entries_5_af,input entries_5_cf);
  wire             bitmap_enable = io_csr_mbmc_BME & ~io_csr_mbmc_CMODE;
  wire             is_having_0 = state_0 == 4'h6;
  wire             is_having_1 = state_1 == 4'h6;
  wire             is_having_2 = state_2 == 4'h6;
  wire             is_having_3 = state_3 == 4'h6;
  wire             is_having_4 = state_4 == 4'h6;
  wire             is_having_5 = state_5 == 4'h6;
  wire             _io_out_valid_T_1 = is_having_1 | is_having_2;
  wire [2:0]       mem_ptr =
    is_having_0 | _io_out_valid_T_1
      ? {1'h0, is_having_0 ? 2'h0 : is_having_1 ? 2'h1 : 2'h2}
      : is_having_3 ? 3'h3 : {2'h2, ~is_having_4};
  wire             io_out_valid_0 =
    is_having_0 | _io_out_valid_T_1 | is_having_3 | is_having_4 | is_having_5;
  wire [7:0]       _GEN_15 =
    {{entries_0_af},
     {entries_0_af},
     {entries_5_af},
     {entries_4_af},
     {entries_3_af},
     {entries_2_af},
     {entries_1_af},
     {entries_0_af}};
  wire [7:0]       _GEN_17 =
    {{entries_0_cf},
     {entries_0_cf},
     {entries_5_cf},
     {entries_4_cf},
     {entries_3_cf},
     {entries_2_cf},
     {entries_1_cf},
     {entries_0_cf}};
  wire io_out_bits_af = bitmap_enable & _GEN_17[mem_ptr] | _GEN_15[mem_ptr];
always @* begin
 // description('[FG-CORE/FC-BEHAVIOR/CK-EVENT-RESULT] AF of first completed slot from indexed fault and current bitmap policy.')
 goal_af: assert ((!(state_0 == 6 ) || io_out_bits_af == (entries_0_af || (entries_0_cf && io_csr_mbmc_BME && !io_csr_mbmc_CMODE))) && (!(state_1 == 6 && state_0 != 6 ) || io_out_bits_af == (entries_1_af || (entries_1_cf && io_csr_mbmc_BME && !io_csr_mbmc_CMODE))) && (!(state_2 == 6 && state_0 != 6 && state_1 != 6 ) || io_out_bits_af == (entries_2_af || (entries_2_cf && io_csr_mbmc_BME && !io_csr_mbmc_CMODE))) && (!(state_3 == 6 && state_0 != 6 && state_1 != 6 && state_2 != 6 ) || io_out_bits_af == (entries_3_af || (entries_3_cf && io_csr_mbmc_BME && !io_csr_mbmc_CMODE))) && (!(state_4 == 6 && state_0 != 6 && state_1 != 6 && state_2 != 6 && state_3 != 6 ) || io_out_bits_af == (entries_4_af || (entries_4_cf && io_csr_mbmc_BME && !io_csr_mbmc_CMODE))) && (!(state_5 == 6 && state_0 != 6 && state_1 != 6 && state_2 != 6 && state_3 != 6 && state_4 != 6 ) || io_out_bits_af == (entries_5_af || (entries_5_cf && io_csr_mbmc_BME && !io_csr_mbmc_CMODE))));
end
endmodule
