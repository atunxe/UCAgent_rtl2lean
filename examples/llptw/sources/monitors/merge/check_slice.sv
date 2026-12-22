module Slice(input io_mem_req_ready,input _mem_arb_io_out_valid,input [37:0] io_in_bits_req_info_vpn,input [1:0] io_in_bits_req_info_s2xlate,input [37:0] _mem_arb_io_out_bits_req_info_vpn,input [1:0] _mem_arb_io_out_bits_req_info_s2xlate,input dup_vec_wait_0,input dup_vec_wait_1,input dup_vec_wait_2,input dup_vec_wait_3,input dup_vec_wait_4,input dup_vec_wait_5);
  wire             _dup_req_fire_T = io_mem_req_ready & _mem_arb_io_out_valid;
  wire             dup_req_fire =
    _dup_req_fire_T
    & io_in_bits_req_info_vpn[37:3] == _mem_arb_io_out_bits_req_info_vpn[37:3]
    & io_in_bits_req_info_s2xlate == _mem_arb_io_out_bits_req_info_s2xlate;
  wire             to_wait =
    (|{dup_vec_wait_0,
       dup_vec_wait_1,
       dup_vec_wait_2,
       dup_vec_wait_3,
       dup_vec_wait_4,
       dup_vec_wait_5}) | dup_req_fire;
always @* begin
 // description('[FG-CORE/FC-BEHAVIOR/CK-DUP-MERGE] Matching read fire requests waiting before enqueue priority.')
 goal_join: assert (!(io_mem_req_ready && _mem_arb_io_out_valid && ((io_in_bits_req_info_vpn ^ _mem_arb_io_out_bits_req_info_vpn) < 8) && io_in_bits_req_info_s2xlate == _mem_arb_io_out_bits_req_info_s2xlate) || to_wait);
end
endmodule
