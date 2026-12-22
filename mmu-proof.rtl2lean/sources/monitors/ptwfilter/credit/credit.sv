module Credit(input [3:0] counter, input io_tlb_req_0_valid, output io_tlb_req_0_ready);
  wire [4:0]       _GEN_7 = {1'h0, counter};
  assign io_tlb_req_0_ready = 5'(_GEN_7 + {4'h0, io_tlb_req_0_valid}) < 5'h9;
  // description('[FG-CORE/FC-ACCEPT/CK-ACCEPT-READY] Credit on both sides of capacity with and without a presented request')
  goal_ready: assert property (io_tlb_req_0_ready == (counter < 8 || (counter == 8 && !io_tlb_req_0_valid)));
endmodule
