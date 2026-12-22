module entry_case;
bit  clock;
bit  reset;
bit [15:0] io_csr_satp_asid;
bit [15:0] io_csr_vsatp_asid;
bit [15:0] io_csr_hgatp_vmid;
bit  io_tlb_req_0_valid;
bit [37:0] io_tlb_req_0_bits_vpn;
bit [1:0] io_tlb_req_0_bits_s2xlate;
bit  io_tlb_req_0_bits_getGpa;
bit  io_tlb_req_1_valid;
bit [37:0] io_tlb_req_1_bits_vpn;
bit [1:0] io_tlb_req_1_bits_s2xlate;
bit  io_tlb_req_1_bits_getGpa;
bit  io_tlb_req_2_valid;
bit [37:0] io_tlb_req_2_bits_vpn;
bit [1:0] io_tlb_req_2_bits_s2xlate;
bit  io_tlb_req_2_bits_getGpa;
bit  io_tlb_req_3_valid;
bit [37:0] io_tlb_req_3_bits_vpn;
bit [1:0] io_tlb_req_3_bits_s2xlate;
bit  io_tlb_req_3_bits_getGpa;
bit  io_ptw_req_0_ready;
wire  io_ptw_req_0_valid;
wire [37:0] io_ptw_req_0_bits_vpn;
wire [1:0] io_ptw_req_0_bits_s2xlate;
bit  io_ptw_resp_valid;
bit [1:0] io_ptw_resp_bits_s2xlate;
bit [34:0] io_ptw_resp_bits_s1_entry_tag;
bit [15:0] io_ptw_resp_bits_s1_entry_asid;
bit [13:0] io_ptw_resp_bits_s1_entry_vmid;
bit  io_ptw_resp_bits_s1_entry_n;
bit  io_ptw_resp_bits_s1_entry_perm_g;
bit [1:0] io_ptw_resp_bits_s1_entry_level;
bit [2:0] io_ptw_resp_bits_s1_addr_low;
bit  io_ptw_resp_bits_s1_valididx_0;
bit  io_ptw_resp_bits_s1_valididx_1;
bit  io_ptw_resp_bits_s1_valididx_2;
bit  io_ptw_resp_bits_s1_valididx_3;
bit  io_ptw_resp_bits_s1_valididx_4;
bit  io_ptw_resp_bits_s1_valididx_5;
bit  io_ptw_resp_bits_s1_valididx_6;
bit  io_ptw_resp_bits_s1_valididx_7;
bit [37:0] io_ptw_resp_bits_s2_entry_tag;
bit [13:0] io_ptw_resp_bits_s2_entry_vmid;
bit  io_ptw_resp_bits_s2_entry_n;
bit [1:0] io_ptw_resp_bits_s2_entry_level;
wire [3:0] io_hint_req_0_id;
wire  io_hint_req_0_full;
wire [3:0] io_hint_req_1_id;
wire  io_hint_req_1_full;
wire [3:0] io_hint_req_2_id;
wire  io_hint_req_2_full;
wire  io_hint_resp_valid;
wire [3:0] io_hint_resp_bits_id;
wire  io_hint_resp_bits_replay_all;
bit  io_flush;
wire  io_refill;
wire  io_getGpa;
bit  io_fastResp_valid;
bit [1:0] io_fastResp_bits_s2xlate;
bit [34:0] io_fastResp_bits_s1_entry_tag;
bit [2:0] io_fastResp_bits_s1_addr_low;
bit [37:0] io_fastResp_bits_s2_entry_tag;
wire  io_fastHint_valid;
wire [3:0] io_fastHint_bits_id;
PTWFilterEntry dut(.*);
task automatic tick; #2; clock=1; #2; clock=0; #2; endtask
initial begin
 for(int m=1;m<=3;m+=2) begin
  for(int prior=0;prior<=1;prior++) begin
   reset=1;tick();reset=0;tick();
   io_tlb_req_0_bits_s2xlate=m[1:0];
   if (prior!=0) begin
    io_tlb_req_0_bits_vpn=0;io_tlb_req_0_valid=1;tick();
    io_tlb_req_0_valid=0;io_ptw_req_0_ready=1;#1;
    if (!io_ptw_req_0_valid || io_ptw_req_0_bits_vpn!=0) $fatal;
    tick();io_ptw_req_0_ready=0;
   end
   io_tlb_req_0_valid=1;io_tlb_req_0_bits_vpn=1;
   io_ptw_resp_valid=1;io_ptw_resp_bits_s1_valididx_0=1;
   io_ptw_resp_bits_s1_entry_level=1;io_ptw_resp_bits_s2xlate=m[1:0]; #1;
   $display("Entry prior_issue=%0d mode=%0d full=%b id=%0d refill=%b",prior,m,io_hint_req_0_full,io_hint_req_0_id,io_refill);
   if (io_hint_req_0_full!=(m==1) || io_refill!=prior[0]) $fatal;
   if (prior==0 && m==3 && io_hint_req_0_id!=3) $fatal;
   tick();io_tlb_req_0_valid=0;io_ptw_resp_valid=0;#1;
   $display("  next_valid=%b vpn=%0d",io_ptw_req_0_valid,io_ptw_req_0_bits_vpn);
   if (io_ptw_req_0_valid!=(m==3) || (m==3 && io_ptw_req_0_bits_vpn!=1)) $fatal;
  end
 end
 // Same key, two lanes at entry and two more offers from lane zero.
 io_ptw_resp_bits_s1_entry_level=0; io_ptw_resp_bits_s2xlate=0;
 io_tlb_req_0_bits_s2xlate=0;io_tlb_req_0_bits_vpn=0;
 for(int mode=0; mode<=3;mode+=3) begin
 io_ptw_resp_bits_s2xlate=mode[1:0];
 io_tlb_req_0_bits_s2xlate=mode[1:0];io_tlb_req_1_bits_s2xlate=mode[1:0];
 for(int f=0; f<4; f++) begin
  int count;
  count=0;
  reset=1;tick();reset=0;tick();
  io_ptw_req_0_ready=1;
  io_tlb_req_0_valid=1; io_tlb_req_1_valid=1;
  io_tlb_req_0_bits_getGpa=f[0]; io_tlb_req_1_bits_getGpa=f[1];
  tick();io_tlb_req_1_valid=0;io_tlb_req_0_bits_getGpa=f[1];
  for(int n=0; n<6;n++) begin
   if (n==2) io_tlb_req_0_valid=0;
   #1;
   if(io_ptw_req_0_valid && io_ptw_req_0_ready) begin
     if(io_ptw_req_0_bits_vpn!=0 || io_ptw_req_0_bits_s2xlate!=mode[1:0]) $fatal;
     count++;
   end
   tick();
  end
  io_ptw_resp_valid=1; #1;
  $display("Dedup mode=%0d first=%b others=%b handshakes=%0d refill=%b returned_getGpa=%b",mode,f[0],f[1],count,io_refill,io_getGpa);
  if(count!=1 || !io_refill || io_getGpa!=f[0]) $fatal;
  tick(); io_ptw_resp_valid=0; io_ptw_req_0_ready=0;
 end
 end
 io_tlb_req_0_bits_s2xlate=0;io_ptw_resp_bits_s2xlate=0;
 // Fill each slot of lane 0, drain the outputs, flush and return a late response.
 reset=1;tick();reset=0;tick();
 io_tlb_req_0_bits_getGpa=1;
 for(int k=0;k<4;k++) begin
  io_tlb_req_0_valid=1;io_tlb_req_0_bits_vpn=38'(k);tick();
  io_tlb_req_0_valid=0;tick();
 end
 io_ptw_req_0_ready=1;
 repeat(4) begin #1; if(!io_ptw_req_0_valid) $fatal; tick(); end
 io_ptw_req_0_ready=0;io_flush=1;tick();io_flush=0;
 io_ptw_resp_valid=1;#1;
 $display("Late response refill=%b hint_valid=%b getGpa=%b",io_refill,io_hint_resp_valid,io_getGpa);
 if(io_refill || io_hint_resp_valid || !io_getGpa) $fatal;
 $finish;
end
endmodule
