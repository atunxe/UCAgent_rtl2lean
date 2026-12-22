module Control(input clock,reset,io_req_valid,io_resp_ready,io_refill_valid,valid,valid_1,
input io_sfence_valid,io_csr_satp_changed,io_csr_vsatp_changed,io_csr_hgatp_changed,io_csr_priv_virt_changed,
input bd_req,te_cgen,hitVec_0,hitVec_1,hitVec_2,hitVec_3,
input mbistBd_ack,mbistBd_re,mbistBd_we,io_r_req_valid,io_w_req_valid,io_broadcast_ram_hold,
input io_csr_mbmc_BCLEAR,merged_bit,input [2:0] _GEN_3,input [3:0] _GEN_4,
output ready,first,second,enable,found,read_en,write_en,occupied,output [1:0] victim,way);
wire stageResp_ready,stageReq_ready,io_r_req_ready;
  wire             flush =
    io_sfence_valid | io_csr_satp_changed | io_csr_vsatp_changed | io_csr_hgatp_changed
    | io_csr_priv_virt_changed;
  wire             bitmapcache_io_r_req_valid = stageReq_ready & io_req_valid;
  wire             leftFire = io_req_valid & stageResp_ready & ~io_refill_valid;
  assign stageReq_ready = stageResp_ready & ~io_refill_valid;
  wire             leftFire_1 = valid & stageResp_ready;
  assign stageResp_ready = ~valid_1 | io_resp_ready;
  wire             _hitWay_T = hitVec_0 | hitVec_1;
  wire             hit = _hitWay_T | hitVec_2 | hitVec_3;
  wire [1:0]       bc_victimWay =
    (&_GEN_4)
      ? {_GEN_3[2], _GEN_3[2] ? _GEN_3[1] : _GEN_3[0]}
      : _GEN_4[0] & _GEN_4[1] ? {1'h1, _GEN_4[2]} : {1'h0, _GEN_4[0]};
  wire [1:0]       hitWay = _hitWay_T ? {1'h0, ~hitVec_0} : {1'h1, ~hitVec_2};
assign first = reset ? 1'h0 : ~flush & (leftFire | ~stageResp_ready & valid);
assign second = reset ? 1'h0 : ~flush & (leftFire_1 | ~stageResp_ready & valid_1);
  wire        rckEn = mbistBd_ack ? mbistBd_re : io_r_req_ready & io_r_req_valid;
  wire        finalRamWen =
    (mbistBd_ack ? mbistBd_we : io_w_req_valid) & ~io_broadcast_ram_hold;
  assign io_r_req_ready = ~io_w_req_valid;
wire E = bitmapcache_io_r_req_valid | ~flush & io_refill_valid | bd_req; wire TE = te_cgen;
assign enable = TE | E;
assign occupied = reset ? 1'b0 : io_csr_mbmc_BCLEAR ? 1'b0 : merged_bit;
assign ready=stageReq_ready; assign victim=bc_victimWay; assign found=hit; assign way=hitWay;
assign read_en=rckEn; assign write_en=finalRamWen;
endmodule
