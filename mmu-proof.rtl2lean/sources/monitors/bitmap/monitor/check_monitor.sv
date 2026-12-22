module BitmapMonitor(
  input          clock,
  input          reset,
  input          io_sfence_valid,
  input          io_csr_satp_changed,
  input          io_csr_vsatp_changed,
  input          io_csr_hgatp_changed,
  input  [57:0]  io_csr_mbmc_BMA,
  input          io_csr_priv_virt_changed,
  input          io_mem_req_ready,
  output         io_mem_req_valid,
  output [47:0]  io_mem_req_bits_addr,
  output [3:0]   io_mem_req_bits_id,
  input          io_mem_resp_valid,
  input  [3:0]   io_mem_resp_bits_id,
  input  [511:0] io_mem_resp_bits_value,
  input          io_mem_req_mask_0,
  input          io_mem_req_mask_1,
  input          io_mem_req_mask_2,
  input          io_mem_req_mask_3,
  input          io_mem_req_mask_4,
  input          io_mem_req_mask_5,
  input          io_mem_req_mask_6,
  input          io_mem_req_mask_7,
  output         io_req_ready,
  input          io_req_valid,
  input  [35:0]  io_req_bits_bmppn,
  input  [2:0]   io_req_bits_id,
  input  [37:0]  io_req_bits_vpn,
  input  [1:0]   io_req_bits_level,
  input  [3:0]   io_req_bits_way_info,
  input          io_req_bits_hptw_bypassed,
  input  [1:0]   io_req_bits_s2xlate,
  input          io_req_bits_n,
  input          io_resp_ready,
  output         io_resp_valid,
  output         io_resp_bits_cf,
  output         io_resp_bits_cfs_0,
  output         io_resp_bits_cfs_1,
  output         io_resp_bits_cfs_2,
  output         io_resp_bits_cfs_3,
  output         io_resp_bits_cfs_4,
  output         io_resp_bits_cfs_5,
  output         io_resp_bits_cfs_6,
  output         io_resp_bits_cfs_7,
  output [2:0]   io_resp_bits_id,
  output [47:0]  io_pmp_req_bits_addr,
  input          io_pmp_resp_ld,
  input          io_pmp_resp_mmio,
  input          io_wakeup_ready,
  output         io_wakeup_valid,
  output [5:0]   io_wakeup_bits_setIndex,
  output [37:0]  io_wakeup_bits_tag,
  output [3:0]   io_wakeup_bits_way_info,
  output [2:0]   io_wakeup_bits_pte_index,
  output         io_wakeup_bits_check_success,
  output [1:0]   io_wakeup_bits_s2xlate,
  input          io_cache_req_ready,
  output         io_cache_req_valid,
  output [7:0]   io_cache_req_bits_order,
  output [35:0]  io_cache_req_bits_tag,
  output         io_cache_resp_ready,
  input          io_cache_resp_valid,
  input          io_cache_resp_bits_hit,
  input          io_cache_resp_bits_cfs_0,
  input          io_cache_resp_bits_cfs_1,
  input          io_cache_resp_bits_cfs_2,
  input          io_cache_resp_bits_cfs_3,
  input          io_cache_resp_bits_cfs_4,
  input          io_cache_resp_bits_cfs_5,
  input          io_cache_resp_bits_cfs_6,
  input          io_cache_resp_bits_cfs_7,
  input  [7:0]   io_cache_resp_bits_order,
  output         io_refill_valid,
  output [35:0]  io_refill_bits_tag,
  output [63:0]  io_refill_bits_data
);
Bitmap dut(.*);
wire cancel = reset | io_sfence_valid | io_csr_satp_changed | io_csr_vsatp_changed | io_csr_hgatp_changed | io_csr_priv_virt_changed;
reg stalled=0;
reg [11:0] saved;
wire [11:0] payload = {io_resp_bits_id,io_resp_bits_cf,io_resp_bits_cfs_7,io_resp_bits_cfs_6,io_resp_bits_cfs_5,io_resp_bits_cfs_4,io_resp_bits_cfs_3,io_resp_bits_cfs_2,io_resp_bits_cfs_1,io_resp_bits_cfs_0};
reg [3:0] accepted=0;
reg from_reset=0;
always @(posedge clock) begin
  stalled <= !cancel && io_resp_valid && !io_resp_ready;
  saved <= payload;
  if (reset) from_reset <= 1;
  if (cancel) accepted <= 0;
  else accepted <= accepted + (io_req_valid && io_req_ready) - (io_resp_valid && io_resp_ready);
end
// description('[FG-CORE/FC-RESP/CK-RESP-PAYLOAD] A stalled response stays valid until acceptance or cancellation')
goal_keep_valid: assert property (cancel || !stalled || io_resp_valid);
// description('[FG-CORE/FC-RESP/CK-RESP-PAYLOAD] Consecutive valid beats under stall retain id and fault payload')
goal_keep_bits: assert property (cancel || !stalled || !io_resp_valid || saved==payload);
// description('[FG-API/FC-REQ-CONTRACT/CK-COVER-FULL] Eight outstanding after reset with the ninth request blocked')
goal_full: cover property (from_reset && !cancel && accepted==8 && io_req_valid && !io_req_ready);
endmodule
