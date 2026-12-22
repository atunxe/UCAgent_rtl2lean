module Gate(input clock, reset, io_wfi_wfiReq, flush, auto_out_a_ready,
input _mem_arb_io_out_valid, input [47:0] _mem_arb_io_out_bits_addr,
input [3:0] _mem_arb_io_out_bits_id,input [15:0] waiting,
output io_wfi_wfiSafe, auto_out_a_valid,output [47:0] auto_out_a_bits_address,
output [3:0] auto_out_a_bits_source);
wire _wfiReq_delay_io_out;
wire waiting_resp_0=waiting[0];
wire waiting_resp_1=waiting[1];
wire waiting_resp_2=waiting[2];
wire waiting_resp_3=waiting[3];
wire waiting_resp_4=waiting[4];
wire waiting_resp_5=waiting[5];
wire waiting_resp_6=waiting[6];
wire waiting_resp_7=waiting[7];
wire waiting_resp_8=waiting[8];
wire waiting_resp_9=waiting[9];
wire waiting_resp_10=waiting[10];
wire waiting_resp_11=waiting[11];
wire waiting_resp_12=waiting[12];
wire waiting_resp_13=waiting[13];
wire waiting_resp_14=waiting[14];
wire waiting_resp_15=waiting[15];
  DelayN_8 wfiReq_delay (
    .clock  (clock),
    .io_in  (io_wfi_wfiReq),
    .io_out (_wfiReq_delay_io_out)
  );
  DelayN_8 io_wfi_wfiSafe_delay (
    .clock  (clock),
    .io_in
      (_wfiReq_delay_io_out
       & ~(waiting_resp_0 | waiting_resp_1 | waiting_resp_2 | waiting_resp_3
           | waiting_resp_4 | waiting_resp_5 | waiting_resp_6 | waiting_resp_7
           | waiting_resp_8 | waiting_resp_9 | waiting_resp_10 | waiting_resp_11
           | waiting_resp_12 | waiting_resp_13 | waiting_resp_14 | waiting_resp_15)),
    .io_out (io_wfi_wfiSafe)
  );
  assign auto_out_a_valid = _mem_arb_io_out_valid & ~flush & ~_wfiReq_delay_io_out;
  assign auto_out_a_bits_source = _mem_arb_io_out_bits_id;
  assign auto_out_a_bits_address = {_mem_arb_io_out_bits_addr[47:6], 6'h0};

reg stalled=0, asked=0, due=0, withdrawn=0;
reg [51:0] payload;
always @(posedge clock) begin
  stalled <= !reset && auto_out_a_valid && !auto_out_a_ready;
  payload <= {auto_out_a_bits_source,auto_out_a_bits_address};
  asked <= !reset && io_wfi_wfiReq;
  due <= !reset && asked && waiting==0;
  withdrawn <= !reset && stalled && asked && !flush && !auto_out_a_valid;
  if (!reset) begin
    // description('[FG-CORE/FC-MEMORY/CK-MEM-REQ-FORMAT] Valid reads are aligned and retain the selected source.')
    goal_format: assert (!auto_out_a_valid || (auto_out_a_bits_address[5:0]==0 && auto_out_a_bits_source==_mem_arb_io_out_bits_id));
    // description('[FG-CORE/FC-MEMORY/CK-MEM-REQ-FORMAT] Backpressured requests stay valid with unchanged payload.')
    goal_hold: assert (!stalled || (auto_out_a_valid && payload=={auto_out_a_bits_source,auto_out_a_bits_address}));
    // description('[FG-CORE/FC-MEMORY/CK-MEM-REQ-FORMAT] A request resumes following WFI withdrawal.')
    goal_resume: cover (withdrawn && auto_out_a_valid && auto_out_a_ready);
    // description('[FG-RECOVERY/FC-FLUSH/CK-WFI-SAFE] Block new reads after WFI and signal safety after drain.')
    goal_safe: assert ((!asked || !auto_out_a_valid) && (!due || io_wfi_wfiSafe));
    // description('[FG-RECOVERY/FC-FLUSH/CK-WFI-SAFE] Empty pipeline reaches WFI safety.')
    goal_idle: cover (due && io_wfi_wfiSafe);
  end
end
endmodule
