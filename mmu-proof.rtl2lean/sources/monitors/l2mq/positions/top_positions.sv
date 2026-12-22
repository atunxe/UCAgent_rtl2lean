module positions(input clock, input [7:0] cmd, input [42:0] payload, output ready, valid);
  L2TlbMissQueue dut(.clock(clock),.reset(cmd[7]),.io_sfence_valid(cmd[0]),
   .io_csr_satp_changed(cmd[1]),.io_csr_vsatp_changed(cmd[2]),.io_csr_hgatp_changed(cmd[3]),.io_csr_priv_virt_changed(cmd[4]),
   .io_in_valid(cmd[5]),.io_in_ready(ready),.io_out_valid(valid),.io_out_ready(cmd[6]),
   .io_in_bits_req_info_vpn(payload[42:5]),.io_in_bits_req_info_s2xlate(payload[4:3]),.io_in_bits_req_info_source(payload[2:1]),.io_in_bits_isLLptw(payload[0]));
endmodule
