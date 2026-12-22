module Slice(input io_csr_mbmc_BME,input io_csr_mbmc_CMODE,input [1:0] entries_0_req_info_s2xlate,input vsStagePf,input gStagePf);
  wire             bitmap_enable = io_csr_mbmc_BME & ~io_csr_mbmc_CMODE;
  wire [3:0]       _state_0_T_10 =
    (&entries_0_req_info_s2xlate) & ~(vsStagePf | gStagePf)
      ? 4'h7
      : bitmap_enable & ~(vsStagePf | (&entries_0_req_info_s2xlate) & gStagePf)
          ? 4'hA
          : 4'h6;
always @* begin
 // description('[FG-CONFIG/FC-CONFIG/CK-BITMAP-CFG] Slot zero normal memory return cannot enter bitmap when disabled.')
 goal_entry: assert (_state_0_T_10 != 10 || (io_csr_mbmc_BME && !io_csr_mbmc_CMODE && !vsStagePf));
 // description('[FG-CONFIG/FC-CONFIG/CK-CSR] Two-stage return takes last walk unless a page fault occurred.')
 goal_stage: assert (entries_0_req_info_s2xlate != 3 || _state_0_T_10 == ((vsStagePf || gStagePf) ? 6 : 7));
end
endmodule
