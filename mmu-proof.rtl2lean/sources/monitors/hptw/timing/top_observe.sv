module Observe(
  input         clock,
  input         reset,
  input         io_sfence_valid,
  input         io_csr_satp_changed,
  input         io_csr_vsatp_changed,
  input  [3:0]  io_csr_hgatp_mode,
  input  [15:0] io_csr_hgatp_vmid,
  input  [43:0] io_csr_hgatp_ppn,
  input         io_csr_hgatp_changed,
  input         io_csr_mbmc_BME,
  input         io_csr_mbmc_CMODE,
  input         io_csr_priv_virt_changed,
  input         io_csr_mPBMTE,
  output        io_req_ready,
  input         io_req_valid,
  input  [1:0]  io_req_bits_source,
  input  [2:0]  io_req_bits_id,
  input  [37:0] io_req_bits_gvpn,
  input  [35:0] io_req_bits_ppn,
  input         io_req_bits_l3Hit,
  input         io_req_bits_l2Hit,
  input         io_req_bits_l1Hit,
  input         io_req_bits_bypassed,
  input         io_req_bits_bitmapCheck_jmp_bitmap_check,
  input  [63:0] io_req_bits_bitmapCheck_pte,
  input  [63:0] io_req_bits_bitmapCheck_ptes_0,
  input  [63:0] io_req_bits_bitmapCheck_ptes_1,
  input  [63:0] io_req_bits_bitmapCheck_ptes_2,
  input  [63:0] io_req_bits_bitmapCheck_ptes_3,
  input  [63:0] io_req_bits_bitmapCheck_ptes_4,
  input  [63:0] io_req_bits_bitmapCheck_ptes_5,
  input  [63:0] io_req_bits_bitmapCheck_ptes_6,
  input  [63:0] io_req_bits_bitmapCheck_ptes_7,
  input  [3:0]  io_req_bits_bitmapCheck_hitway,
  input         io_req_bits_bitmapCheck_fromSP,
  input  [1:0]  io_req_bits_bitmapCheck_SPlevel,
  input         io_resp_ready,
  output        io_resp_valid,
  output [37:0] io_resp_bits_resp_entry_tag,
  output [13:0] io_resp_bits_resp_entry_vmid,
  output        io_resp_bits_resp_entry_n,
  output [1:0]  io_resp_bits_resp_entry_pbmt,
  output [37:0] io_resp_bits_resp_entry_ppn,
  output        io_resp_bits_resp_entry_perm_d,
  output        io_resp_bits_resp_entry_perm_a,
  output        io_resp_bits_resp_entry_perm_x,
  output        io_resp_bits_resp_entry_perm_w,
  output        io_resp_bits_resp_entry_perm_r,
  output [1:0]  io_resp_bits_resp_entry_level,
  output        io_resp_bits_resp_gpf,
  output        io_resp_bits_resp_gaf,
  output [3:0]  io_resp_bits_id,
  input         io_mem_req_ready,
  output        io_mem_req_valid,
  output [47:0] io_mem_req_bits_addr,
  output        io_mem_req_bits_hptw_bypassed,
  input         io_mem_resp_valid,
  input  [63:0] io_mem_resp_bits,
  input         io_mem_mask,
  output [37:0] io_refill_req_info_vpn,
  output [1:0]  io_refill_req_info_source,
  output [1:0]  io_refill_level,
  output [47:0] io_pmp_req_bits_addr,
  input         io_pmp_resp_ld,
  input         io_pmp_resp_mmio,
  input         io_bitmap_req_ready,
  output        io_bitmap_req_valid,
  output [35:0] io_bitmap_req_bits_bmppn,
  output [37:0] io_bitmap_req_bits_vpn,
  output [1:0]  io_bitmap_req_bits_level,
  output [3:0]  io_bitmap_req_bits_way_info,
  output        io_bitmap_req_bits_hptw_bypassed,
  output        io_bitmap_req_bits_n,
  output        io_bitmap_resp_ready,
  input         io_bitmap_resp_valid,
  input         io_bitmap_resp_bits_cf,
  input  [3:0]  io_l0_way_info
);
 HPTW dut(.*);
 wire cancel = io_sfence_valid || io_csr_satp_changed || io_csr_vsatp_changed || io_csr_hgatp_changed || io_csr_priv_virt_changed;
 reg mid=0, check_next=0, denied=0, restart=0, jump=0, waiting=0, simultaneous=0;
 reg [47:0] sampled;
 always @(posedge clock) begin
   mid <= !reset && !cancel && io_mem_resp_valid && io_mem_resp_bits[7:0]==8'h01 && !io_csr_mbmc_BME;
   check_next <= !reset && !cancel && mid && !io_pmp_resp_ld && !io_pmp_resp_mmio;
   sampled <= io_pmp_req_bits_addr;
   if (!reset && check_next && io_mem_req_valid) begin
     // description('[FG-MEM/FC-MEM/CK-PMP-FAULT] The PTE read must use the address just authorized by PMP at the inter-level update.')
     goal_pmp_address: assert(io_mem_req_bits_addr == sampled);
   end
   denied <= !reset && !cancel && !io_req_ready && io_pmp_resp_ld;
   restart <= reset && denied;
   jump <= !reset && !cancel && restart && io_req_ready && io_req_valid && io_req_bits_bitmapCheck_jmp_bitmap_check;
   waiting <= jump && io_bitmap_req_valid && !io_bitmap_resp_valid && !cancel && !reset;
   simultaneous <= !reset && cancel && io_req_ready && io_req_valid;
   // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-RECOVERY] GAF appears after denial, reset and first cached request without bitmap response.')
   goal_inherit: cover(!reset && waiting && io_resp_valid && io_resp_bits_resp_gaf && !io_bitmap_resp_valid);
   // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-RECOVERY] Flush cancels concurrent request acceptance.')
   goal_overlap: cover(!reset && simultaneous && io_req_ready && !io_mem_req_valid && !io_resp_valid && !io_bitmap_req_valid);
 end
endmodule
