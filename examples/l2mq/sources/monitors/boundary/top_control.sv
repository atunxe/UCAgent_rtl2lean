module control(input clock,reset,input [4:0] flush,input push,pop,input [42:0] payload,output ready,valid);
  L2TlbMissQueue dut(.clock(clock),.reset(reset),.io_sfence_valid(flush[0]),
   .io_csr_satp_changed(flush[1]),.io_csr_vsatp_changed(flush[2]),.io_csr_hgatp_changed(flush[3]),.io_csr_priv_virt_changed(flush[4]),
   .io_in_valid(push),.io_in_ready(ready),.io_out_valid(valid),.io_out_ready(pop),
   .io_in_bits_req_info_vpn(payload[42:5]),.io_in_bits_req_info_s2xlate(payload[4:3]),.io_in_bits_req_info_source(payload[2:1]),.io_in_bits_isLLptw(payload[0]));
  reg stalled=0;
  reg [42:0] prev_data;
  reg [6:0] phase=0;
  always @(posedge clock) begin
    stalled <= !reset && push && !ready;
    prev_data <= payload;
    // description('[FG-API/FC-INPUT-CONTRACT/CK-API-INPUT] Input data remains stable while waiting through acceptance.')
    env_stable: assume (!stalled || reset || !push || payload==prev_data);
    if (reset) phase<=1;
    else if (|flush) phase<=0;
    else if (phase==1 && ready && !valid && !push && pop) phase<=2;
    else if (phase>=2 && phase<=41 && ready && push && !pop && (valid==(phase!=2))) phase<=phase+1;
    else if (phase==42 && !ready && valid && push && !pop) phase<=43;
    else if (phase==43 && !ready && valid && push && pop) phase<=44;
    else if (phase==44 && ready && valid && push && pop) phase<=45;
    else if (phase>=45 && phase<=83 && ready && valid && !push && pop) phase<=phase+1;
    else phase<=0;
    // description('[FG-CORE/FC-CAPACITY/CK-BOUNDARY] Empty attempt, forty writes, continued full stall, simultaneous transfer, both wraps and empty again.')
    goal_roundtrip: cover (!reset && !flush && phase==84 && ready && !valid);
  end
endmodule
