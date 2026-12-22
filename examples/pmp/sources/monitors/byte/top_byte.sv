module ByteCheck(input clock,reset,io_distribute_csr_w_valid,
 input [11:0] io_distribute_csr_w_bits_addr, input [63:0] io_distribute_csr_w_bits_data,
 output io_pmp_0_cfg_l, io_pmp_0_cfg_x, io_pmp_0_cfg_w, io_pmp_0_cfg_r,
 output [1:0] io_pmp_0_cfg_a);
 PMP dut(.clock(clock),.reset(reset),.io_distribute_csr_w_valid(io_distribute_csr_w_valid),
   .io_distribute_csr_w_bits_addr(io_distribute_csr_w_bits_addr),
   .io_distribute_csr_w_bits_data(io_distribute_csr_w_bits_data),
   .io_pmp_0_cfg_l(io_pmp_0_cfg_l),.io_pmp_0_cfg_a(io_pmp_0_cfg_a),
   .io_pmp_0_cfg_x(io_pmp_0_cfg_x),.io_pmp_0_cfg_w(io_pmp_0_cfg_w),.io_pmp_0_cfg_r(io_pmp_0_cfg_r));
endmodule
