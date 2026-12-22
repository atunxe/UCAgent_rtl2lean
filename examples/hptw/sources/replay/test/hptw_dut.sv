module Stall(input clock,reset,io_req_valid,io_mem_mask,io_mem_req_ready,io_sfence_valid,
 output io_req_ready,io_mem_req_valid,output [47:0] io_mem_req_bits_addr);
 HPTW dut(
    .clock(clock),
    .reset(reset),
    .io_sfence_valid(io_sfence_valid),
    .io_csr_satp_changed(1'd0),
    .io_csr_vsatp_changed(1'd0),
    .io_csr_hgatp_mode(4'd0),
    .io_csr_hgatp_vmid(16'd0),
    .io_csr_hgatp_ppn(44'd0),
    .io_csr_hgatp_changed(1'd0),
    .io_csr_mbmc_BME(1'd0),
    .io_csr_mbmc_CMODE(1'd0),
    .io_csr_priv_virt_changed(1'd0),
    .io_csr_mPBMTE(1'd0),
    .io_req_valid(io_req_valid),
    .io_req_bits_source(2'd0),
    .io_req_bits_id(3'd0),
    .io_req_bits_gvpn(38'd0),
    .io_req_bits_ppn(36'd0),
    .io_req_bits_l3Hit(1'd0),
    .io_req_bits_l2Hit(1'd0),
    .io_req_bits_l1Hit(1'd0),
    .io_req_bits_bypassed(1'd0),
    .io_req_bits_bitmapCheck_jmp_bitmap_check(1'd0),
    .io_req_bits_bitmapCheck_pte(64'd0),
    .io_req_bits_bitmapCheck_ptes_0(64'd0),
    .io_req_bits_bitmapCheck_ptes_1(64'd0),
    .io_req_bits_bitmapCheck_ptes_2(64'd0),
    .io_req_bits_bitmapCheck_ptes_3(64'd0),
    .io_req_bits_bitmapCheck_ptes_4(64'd0),
    .io_req_bits_bitmapCheck_ptes_5(64'd0),
    .io_req_bits_bitmapCheck_ptes_6(64'd0),
    .io_req_bits_bitmapCheck_ptes_7(64'd0),
    .io_req_bits_bitmapCheck_hitway(4'd0),
    .io_req_bits_bitmapCheck_fromSP(1'd0),
    .io_req_bits_bitmapCheck_SPlevel(2'd0),
    .io_resp_ready(1'd0),
    .io_mem_req_ready(io_mem_req_ready),
    .io_mem_resp_valid(1'd0),
    .io_mem_resp_bits(64'd0),
    .io_mem_mask(io_mem_mask),
    .io_pmp_resp_ld(1'd0),
    .io_pmp_resp_mmio(1'd0),
    .io_bitmap_req_ready(1'd0),
    .io_bitmap_resp_valid(1'd0),
    .io_bitmap_resp_bits_cf(1'd0),
    .io_l0_way_info(4'd0),
    .io_req_ready(io_req_ready),.io_mem_req_valid(io_mem_req_valid),.io_mem_req_bits_addr(io_mem_req_bits_addr));
 reg stalled=0;
 reg [47:0] prev_addr;
 reg withdrawn=0;
 always @(posedge clock) begin
   stalled <= !reset && !io_sfence_valid && io_mem_req_valid && !io_mem_req_ready;
   prev_addr <= io_mem_req_bits_addr;
   withdrawn <= stalled && !reset && !io_sfence_valid && io_mem_mask && !io_mem_req_valid;
   if (!reset && stalled) begin
     // description('[FG-MEM/FC-MEM/CK-MEM-HS] Stalled request stays valid with unchanged address until accepted.')
     goal_hold: assert(io_mem_req_valid && io_mem_req_bits_addr==prev_addr);
   end
   // description('[FG-WALK/FC-WALK/CK-COVER-BOUNDARY] Mask withdrawal followed by a successful retry.')
   goal_retry: cover(!reset && withdrawn && io_mem_req_valid && io_mem_req_ready);
 end
endmodule
