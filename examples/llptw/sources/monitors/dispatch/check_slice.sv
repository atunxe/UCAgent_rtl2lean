module Slice(input io_sfence_valid,input io_csr_satp_changed,input io_csr_vsatp_changed,input io_csr_hgatp_changed,input io_csr_priv_virt_changed,input io_hptw_req_ready,input _hptw_req_arb_io_out_valid,input _mem_arb_io_out_valid,input _bitmap_arb_io_out_valid);
  wire             flush =
    io_sfence_valid | io_csr_satp_changed | io_csr_vsatp_changed | io_csr_hgatp_changed
    | io_csr_priv_virt_changed;
  wire             io_mem_req_valid_0 = _mem_arb_io_out_valid & ~flush;
  wire io_mem_req_valid = io_mem_req_valid_0;
  wire io_hptw_req_valid = io_hptw_req_ready & _hptw_req_arb_io_out_valid & ~flush;
  wire io_bitmap_req_valid = _bitmap_arb_io_out_valid & ~flush;
always @* begin
 // description('[FG-CORE/FC-BEHAVIOR/CK-HPTW-REQ] No HPTW presentation under backpressure.')
 goal_handshake: assert (!io_hptw_req_valid || io_hptw_req_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-RECOVERY] All five flush causes suppress three requests.')
 goal_cancel: assert (!(io_sfence_valid || io_csr_satp_changed || io_csr_vsatp_changed || io_csr_hgatp_changed || io_csr_priv_virt_changed) || !(io_mem_req_valid || io_bitmap_req_valid || io_hptw_req_valid));
end
endmodule
