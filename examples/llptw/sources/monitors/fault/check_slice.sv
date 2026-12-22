module Slice(input io_pmp_0_resp_ld,input io_pmp_0_resp_mmio,input io_pmp_1_resp_ld,input io_pmp_1_resp_mmio,input io_hptw_resp_bits_h_resp_gaf,input io_hptw_resp_bits_h_resp_gpf,input io_hptw_resp_bits_h_resp_entry_perm_r);
  wire             accessFault = io_pmp_0_resp_ld | io_pmp_0_resp_mmio;
  wire [3:0]       _state_T = {2'h1, accessFault, 1'h0};
  wire             accessFault_1 = io_pmp_1_resp_ld | io_pmp_1_resp_mmio;
  wire [3:0]       _state_T_1 = {2'h1, accessFault_1, 1'h0};
  wire             check_g_perm_fail =
    ~io_hptw_resp_bits_h_resp_gaf & ~io_hptw_resp_bits_h_resp_entry_perm_r;
  wire             _GEN_221 =
    check_g_perm_fail | io_hptw_resp_bits_h_resp_gaf | io_hptw_resp_bits_h_resp_gpf;
always @* begin
 // description('[FG-CORE/FC-BEHAVIOR/CK-PMP-FAULT] Both PMP branch targets: result on fault and read on success.')
 goal_pmp: assert ((_state_T == ((io_pmp_0_resp_ld || io_pmp_0_resp_mmio) ? 4'd6 : 4'd4)) && (_state_T_1 == ((io_pmp_1_resp_ld || io_pmp_1_resp_mmio) ? 4'd6 : 4'd4)));
 // description('[FG-CORE/FC-BEHAVIOR/CK-HPTW-RESP] First response permission and fault classification.')
 goal_permission: assert (_GEN_221 == !(io_hptw_resp_bits_h_resp_entry_perm_r && !io_hptw_resp_bits_h_resp_gpf && !io_hptw_resp_bits_h_resp_gaf));
end
endmodule
