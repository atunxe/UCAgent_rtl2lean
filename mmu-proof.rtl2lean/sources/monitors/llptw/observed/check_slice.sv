module Slice(input [3:0] state_0,input [3:0] state_1,input [3:0] state_2,input [3:0] state_3,input [3:0] state_4,input [3:0] state_5,input io_sfence_valid,input io_csr_satp_changed,input io_csr_vsatp_changed,input io_csr_hgatp_changed,input io_csr_priv_virt_changed,input io_csr_mbmc_BME,input io_csr_mbmc_CMODE,input _bitmap_arb_io_out_valid,input stalled_out,input stalled_cache,input [3:0] prev_id,input [37:0] prev_vpn,input [37:0] entries_0_req_info_vpn,input [1:0] entries_0_req_info_s2xlate,input [1:0] entries_0_req_info_source,input [37:0] entries_1_req_info_vpn,input [1:0] entries_1_req_info_s2xlate,input [1:0] entries_1_req_info_source,input [37:0] entries_2_req_info_vpn,input [1:0] entries_2_req_info_s2xlate,input [1:0] entries_2_req_info_source,input [37:0] entries_3_req_info_vpn,input [1:0] entries_3_req_info_s2xlate,input [1:0] entries_3_req_info_source,input [37:0] entries_4_req_info_vpn,input [1:0] entries_4_req_info_s2xlate,input [1:0] entries_4_req_info_source,input [37:0] entries_5_req_info_vpn,input [1:0] entries_5_req_info_s2xlate,input [1:0] entries_5_req_info_source,output [63:0] observations);
  wire             bitmap_enable = io_csr_mbmc_BME & ~io_csr_mbmc_CMODE;
  wire             flush =
    io_sfence_valid | io_csr_satp_changed | io_csr_vsatp_changed | io_csr_hgatp_changed
    | io_csr_priv_virt_changed;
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
  wire             _io_out_valid_T_1 = is_having_1 | is_having_2;
  wire [2:0]       mem_ptr =
    is_having_0 | _io_out_valid_T_1
      ? {1'h0, is_having_0 ? 2'h0 : is_having_1 ? 2'h1 : 2'h2}
      : is_having_3 ? 3'h3 : {2'h2, ~is_having_4};
  wire             io_out_valid_0 =
    is_having_0 | _io_out_valid_T_1 | is_having_3 | is_having_4 | is_having_5;
  wire [5:0]       _io_cache_valid_T =
    {is_cache_0, is_cache_1, is_cache_2, is_cache_3, is_cache_4, is_cache_5};
  wire [41:0]      _io_cache_bits_T_26 =
    {is_cache_0 ? entries_0_req_info_vpn : 38'h0,
     is_cache_0 ? entries_0_req_info_s2xlate : 2'h0,
     is_cache_0 ? entries_0_req_info_source : 2'h0}
    | {is_cache_1 ? entries_1_req_info_vpn : 38'h0,
       is_cache_1 ? entries_1_req_info_s2xlate : 2'h0,
       is_cache_1 ? entries_1_req_info_source : 2'h0}
    | {is_cache_2 ? entries_2_req_info_vpn : 38'h0,
       is_cache_2 ? entries_2_req_info_s2xlate : 2'h0,
       is_cache_2 ? entries_2_req_info_source : 2'h0}
    | {is_cache_3 ? entries_3_req_info_vpn : 38'h0,
       is_cache_3 ? entries_3_req_info_s2xlate : 2'h0,
       is_cache_3 ? entries_3_req_info_source : 2'h0}
    | {is_cache_4 ? entries_4_req_info_vpn : 38'h0,
       is_cache_4 ? entries_4_req_info_s2xlate : 2'h0,
       is_cache_4 ? entries_4_req_info_source : 2'h0}
    | {is_cache_5 ? entries_5_req_info_vpn : 38'h0,
       is_cache_5 ? entries_5_req_info_s2xlate : 2'h0,
       is_cache_5 ? entries_5_req_info_source : 2'h0};
  wire io_out_valid = io_out_valid_0;
  wire [3:0] io_out_bits_id = {1'h0, mem_ptr};
  wire io_cache_valid = |_io_cache_valid_T;
  wire [37:0] io_cache_bits_vpn = _io_cache_bits_T_26[41:4];
  wire io_bitmap_req_valid = _bitmap_arb_io_out_valid & ~flush;
assign observations = {18'b0,io_out_valid,io_out_bits_id,io_cache_valid,io_cache_bits_vpn,io_bitmap_req_valid,bitmap_enable};
always @* begin
 // description('[FG-CORE/FC-BEHAVIOR/CK-OUT-HANDSHAKE] Previous stalled ID supplied from original RTL trace.')
 goal_stable_id: assert (flush || !stalled_out || (io_out_valid && io_out_bits_id == prev_id));
 // description('[FG-CORE/FC-BEHAVIOR/CK-CACHE] Previous stalled VPN supplied from original RTL trace.')
 goal_stable_cache: assert (flush || !stalled_cache || (io_cache_valid && io_cache_bits_vpn == prev_vpn));
 // description('[FG-RECOVERY/FC-RECOVERY/CK-RECOVERY] Strict flush sampling before edge.')
 goal_immediate: assert (!flush || !(io_out_valid || io_cache_valid));
 // description('[FG-CONFIG/FC-CONFIG/CK-BITMAP-CFG] Current configuration gates visible request.')
 goal_live: assert (!io_bitmap_req_valid || bitmap_enable);
end
endmodule
