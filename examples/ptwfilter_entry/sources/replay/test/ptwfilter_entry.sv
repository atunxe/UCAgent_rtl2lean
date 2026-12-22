module witness;
bit [0:0] clock;
bit [0:0] reset;
bit [15:0] io_csr_satp_asid;
bit [15:0] io_csr_vsatp_asid;
bit [15:0] io_csr_hgatp_vmid;
bit [0:0] io_tlb_req_0_valid;
bit [37:0] io_tlb_req_0_bits_vpn;
bit [1:0] io_tlb_req_0_bits_s2xlate;
bit [0:0] io_tlb_req_0_bits_getGpa;
bit [0:0] io_tlb_req_1_valid;
bit [37:0] io_tlb_req_1_bits_vpn;
bit [1:0] io_tlb_req_1_bits_s2xlate;
bit [0:0] io_tlb_req_1_bits_getGpa;
bit [0:0] io_tlb_req_2_valid;
bit [37:0] io_tlb_req_2_bits_vpn;
bit [1:0] io_tlb_req_2_bits_s2xlate;
bit [0:0] io_tlb_req_2_bits_getGpa;
bit [0:0] io_tlb_req_3_valid;
bit [37:0] io_tlb_req_3_bits_vpn;
bit [1:0] io_tlb_req_3_bits_s2xlate;
bit [0:0] io_tlb_req_3_bits_getGpa;
bit [0:0] io_ptw_req_0_ready;
wire [0:0] io_ptw_req_0_valid;
wire [37:0] io_ptw_req_0_bits_vpn;
wire [1:0] io_ptw_req_0_bits_s2xlate;
bit [0:0] io_ptw_resp_valid;
bit [1:0] io_ptw_resp_bits_s2xlate;
bit [34:0] io_ptw_resp_bits_s1_entry_tag;
bit [15:0] io_ptw_resp_bits_s1_entry_asid;
bit [13:0] io_ptw_resp_bits_s1_entry_vmid;
bit [0:0] io_ptw_resp_bits_s1_entry_n;
bit [0:0] io_ptw_resp_bits_s1_entry_perm_g;
bit [1:0] io_ptw_resp_bits_s1_entry_level;
bit [2:0] io_ptw_resp_bits_s1_addr_low;
bit [0:0] io_ptw_resp_bits_s1_valididx_0;
bit [0:0] io_ptw_resp_bits_s1_valididx_1;
bit [0:0] io_ptw_resp_bits_s1_valididx_2;
bit [0:0] io_ptw_resp_bits_s1_valididx_3;
bit [0:0] io_ptw_resp_bits_s1_valididx_4;
bit [0:0] io_ptw_resp_bits_s1_valididx_5;
bit [0:0] io_ptw_resp_bits_s1_valididx_6;
bit [0:0] io_ptw_resp_bits_s1_valididx_7;
bit [37:0] io_ptw_resp_bits_s2_entry_tag;
bit [13:0] io_ptw_resp_bits_s2_entry_vmid;
bit [0:0] io_ptw_resp_bits_s2_entry_n;
bit [1:0] io_ptw_resp_bits_s2_entry_level;
wire [3:0] io_hint_req_0_id;
wire [0:0] io_hint_req_0_full;
wire [3:0] io_hint_req_1_id;
wire [0:0] io_hint_req_1_full;
wire [3:0] io_hint_req_2_id;
wire [0:0] io_hint_req_2_full;
wire [0:0] io_hint_resp_valid;
wire [3:0] io_hint_resp_bits_id;
wire [0:0] io_hint_resp_bits_replay_all;
bit [0:0] io_flush;
wire [0:0] io_refill;
wire [0:0] io_getGpa;
bit [0:0] io_fastResp_valid;
bit [1:0] io_fastResp_bits_s2xlate;
bit [34:0] io_fastResp_bits_s1_entry_tag;
bit [2:0] io_fastResp_bits_s1_addr_low;
bit [37:0] io_fastResp_bits_s2_entry_tag;
wire [0:0] io_fastHint_valid;
wire [3:0] io_fastHint_bits_id;
PTWFilterEntry dut(.*);
integer errors=0;
initial begin
if ($test$plusargs("case0")) begin
$display("CASE p1_goal_stall_hold");
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h1;
#2;
$display("t=0 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h0) begin $display("DIFF io_hint_req_1_id expected=0x0 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h0) begin $display("DIFF io_hint_req_2_id expected=0x0 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=1 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h0) begin $display("DIFF io_hint_req_1_id expected=0x0 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h0) begin $display("DIFF io_hint_req_2_id expected=0x0 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h5;
io_tlb_req_0_valid=1'h1;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=2 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h0) begin $display("DIFF io_hint_req_1_id expected=0x0 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h0) begin $display("DIFF io_hint_req_2_id expected=0x0 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h9;
io_tlb_req_3_valid=1'h1;
reset=1'h0;
#2;
$display("t=3 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h0) begin $display("DIFF io_hint_req_1_id expected=0x0 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h0) begin $display("DIFF io_hint_req_2_id expected=0x0 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h5) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x5 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=4 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h0) begin $display("DIFF io_hint_req_1_id expected=0x0 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h0) begin $display("DIFF io_hint_req_2_id expected=0x0 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h9) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x9 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
end
if ($test$plusargs("case1")) begin
$display("CASE p2_goal_gpa_needs_hit");
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h1;
#2;
$display("t=0 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h0) begin $display("DIFF io_hint_req_1_id expected=0x0 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h0) begin $display("DIFF io_hint_req_2_id expected=0x0 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=1 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h0) begin $display("DIFF io_hint_req_1_id expected=0x0 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h0) begin $display("DIFF io_hint_req_2_id expected=0x0 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h1;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h1;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=2 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=3 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h1;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h1;
io_tlb_req_0_valid=1'h1;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=4 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h2) begin $display("DIFF io_hint_req_0_id expected=0x2 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=5 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h1;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h2;
io_tlb_req_0_valid=1'h1;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=6 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h1) begin $display("DIFF io_hint_req_0_id expected=0x1 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=7 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h1;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h3;
io_tlb_req_0_valid=1'h1;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=8 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=9 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h1) begin $display("DIFF io_hint_req_0_full expected=0x1 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h1;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=10 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h1) begin $display("DIFF io_hint_req_0_full expected=0x1 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h1;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=11 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h1) begin $display("DIFF io_hint_req_0_full expected=0x1 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h1) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x1 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h1;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=12 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h1) begin $display("DIFF io_hint_req_0_full expected=0x1 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h2) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x2 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h1;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=13 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h1) begin $display("DIFF io_hint_req_0_full expected=0x1 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h3) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x3 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h1;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=14 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h1) begin $display("DIFF io_hint_req_0_full expected=0x1 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h3) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x3 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h1;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h1;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=15 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h1) begin $display("DIFF io_getGpa expected=0x1 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h1) begin $display("DIFF io_hint_req_0_full expected=0x1 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h1) begin $display("DIFF io_hint_req_1_full expected=0x1 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h0) begin $display("DIFF io_hint_req_1_id expected=0x0 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h1) begin $display("DIFF io_hint_req_2_full expected=0x1 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h0) begin $display("DIFF io_hint_req_2_id expected=0x0 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h3) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x3 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
end
if ($test$plusargs("case2")) begin
$display("CASE p3_goal_fine_page_accept");
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h1;
#2;
$display("t=0 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h0) begin $display("DIFF io_hint_req_1_id expected=0x0 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h0) begin $display("DIFF io_hint_req_2_id expected=0x0 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=1 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h0) begin $display("DIFF io_hint_req_1_id expected=0x0 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h0) begin $display("DIFF io_hint_req_2_id expected=0x0 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h1;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h1;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h1;
io_ptw_resp_valid=1'h1;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h1;
io_tlb_req_0_bits_vpn=38'h1;
io_tlb_req_0_valid=1'h1;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=2 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h1) begin $display("DIFF io_hint_req_0_full expected=0x1 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h0) begin $display("DIFF io_hint_req_1_id expected=0x0 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h0) begin $display("DIFF io_hint_req_2_id expected=0x0 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=3 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h0) begin $display("DIFF io_hint_req_1_id expected=0x0 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h0) begin $display("DIFF io_hint_req_2_id expected=0x0 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
end
if ($test$plusargs("case3")) begin
$display("CASE p4_goal_fine_page_hint");
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h1;
#2;
$display("t=0 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h0) begin $display("DIFF io_hint_req_1_id expected=0x0 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h0) begin $display("DIFF io_hint_req_2_id expected=0x0 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=1 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h0) begin $display("DIFF io_hint_req_1_id expected=0x0 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h0) begin $display("DIFF io_hint_req_2_id expected=0x0 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h1;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h1;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h1;
io_ptw_resp_valid=1'h1;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h1;
io_tlb_req_0_bits_vpn=38'h1;
io_tlb_req_0_valid=1'h1;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=2 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h1) begin $display("DIFF io_hint_req_0_full expected=0x1 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h0) begin $display("DIFF io_hint_req_1_id expected=0x0 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h0) begin $display("DIFF io_hint_req_2_id expected=0x0 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
end
if ($test$plusargs("case4")) begin
$display("CASE p5_goal_no_stale_completion");
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h1;
#2;
$display("t=0 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h0) begin $display("DIFF io_hint_req_1_id expected=0x0 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h0) begin $display("DIFF io_hint_req_2_id expected=0x0 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=1 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h0) begin $display("DIFF io_hint_req_1_id expected=0x0 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h0) begin $display("DIFF io_hint_req_2_id expected=0x0 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h1;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h1;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=2 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=3 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h1;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h1;
io_tlb_req_0_valid=1'h1;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=4 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h2) begin $display("DIFF io_hint_req_0_id expected=0x2 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=5 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h1;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h2;
io_tlb_req_0_valid=1'h1;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=6 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h1) begin $display("DIFF io_hint_req_0_id expected=0x1 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=7 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h1;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h3;
io_tlb_req_0_valid=1'h1;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=8 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h0) begin $display("DIFF io_hint_req_0_full expected=0x0 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=9 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h1) begin $display("DIFF io_hint_req_0_full expected=0x1 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h1;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=10 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h1) begin $display("DIFF io_hint_req_0_full expected=0x1 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h0) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x0 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h1;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=11 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h1) begin $display("DIFF io_hint_req_0_full expected=0x1 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h1) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x1 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h1;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=12 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h1) begin $display("DIFF io_hint_req_0_full expected=0x1 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h2) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x2 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h1;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=13 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h1) begin $display("DIFF io_hint_req_0_full expected=0x1 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h3) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x3 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h1) begin $display("DIFF io_ptw_req_0_valid expected=0x1 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h1;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h0;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h0;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=14 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h0) begin $display("DIFF io_getGpa expected=0x0 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h1) begin $display("DIFF io_hint_req_0_full expected=0x1 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h3) begin $display("DIFF io_hint_req_0_id expected=0x3 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h0) begin $display("DIFF io_hint_req_1_full expected=0x0 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h3) begin $display("DIFF io_hint_req_1_id expected=0x3 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h0) begin $display("DIFF io_hint_req_2_full expected=0x0 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h3) begin $display("DIFF io_hint_req_2_id expected=0x3 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h3) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x3 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
io_csr_hgatp_vmid=16'h0;
io_csr_satp_asid=16'h0;
io_csr_vsatp_asid=16'h0;
io_fastResp_bits_s1_addr_low=3'h0;
io_fastResp_bits_s1_entry_tag=35'h0;
io_fastResp_bits_s2_entry_tag=38'h0;
io_fastResp_bits_s2xlate=2'h0;
io_fastResp_valid=1'h0;
io_flush=1'h0;
io_ptw_req_0_ready=1'h0;
io_ptw_resp_bits_s1_addr_low=3'h0;
io_ptw_resp_bits_s1_entry_asid=16'h0;
io_ptw_resp_bits_s1_entry_level=2'h0;
io_ptw_resp_bits_s1_entry_n=1'h0;
io_ptw_resp_bits_s1_entry_perm_g=1'h0;
io_ptw_resp_bits_s1_entry_tag=35'h0;
io_ptw_resp_bits_s1_entry_vmid=14'h0;
io_ptw_resp_bits_s1_valididx_0=1'h1;
io_ptw_resp_bits_s1_valididx_1=1'h0;
io_ptw_resp_bits_s1_valididx_2=1'h0;
io_ptw_resp_bits_s1_valididx_3=1'h0;
io_ptw_resp_bits_s1_valididx_4=1'h0;
io_ptw_resp_bits_s1_valididx_5=1'h0;
io_ptw_resp_bits_s1_valididx_6=1'h0;
io_ptw_resp_bits_s1_valididx_7=1'h0;
io_ptw_resp_bits_s2_entry_level=2'h0;
io_ptw_resp_bits_s2_entry_n=1'h0;
io_ptw_resp_bits_s2_entry_tag=38'h0;
io_ptw_resp_bits_s2_entry_vmid=14'h0;
io_ptw_resp_bits_s2xlate=2'h0;
io_ptw_resp_valid=1'h1;
io_tlb_req_0_bits_getGpa=1'h0;
io_tlb_req_0_bits_s2xlate=2'h0;
io_tlb_req_0_bits_vpn=38'h0;
io_tlb_req_0_valid=1'h0;
io_tlb_req_1_bits_getGpa=1'h0;
io_tlb_req_1_bits_s2xlate=2'h0;
io_tlb_req_1_bits_vpn=38'h0;
io_tlb_req_1_valid=1'h0;
io_tlb_req_2_bits_getGpa=1'h0;
io_tlb_req_2_bits_s2xlate=2'h0;
io_tlb_req_2_bits_vpn=38'h0;
io_tlb_req_2_valid=1'h0;
io_tlb_req_3_bits_getGpa=1'h0;
io_tlb_req_3_bits_s2xlate=2'h0;
io_tlb_req_3_bits_vpn=38'h0;
io_tlb_req_3_valid=1'h0;
reset=1'h0;
#2;
$display("t=15 io_flush=%0h io_ptw_resp_valid=%0h io_ptw_req_0_ready=%0h io_ptw_req_0_valid=%0h io_ptw_req_0_bits_vpn=%0h io_refill=%0h io_getGpa=%0h io_hint_req_0_full=%0h io_hint_resp_valid=%0h",io_flush,io_ptw_resp_valid,io_ptw_req_0_ready,io_ptw_req_0_valid,io_ptw_req_0_bits_vpn,io_refill,io_getGpa,io_hint_req_0_full,io_hint_resp_valid);
if (io_fastHint_bits_id !== 4'h0) begin $display("DIFF io_fastHint_bits_id expected=0x0 got=%0h",io_fastHint_bits_id); errors++; end
if (io_fastHint_valid !== 1'h0) begin $display("DIFF io_fastHint_valid expected=0x0 got=%0h",io_fastHint_valid); errors++; end
if (io_getGpa !== 1'h1) begin $display("DIFF io_getGpa expected=0x1 got=%0h",io_getGpa); errors++; end
if (io_hint_req_0_full !== 1'h1) begin $display("DIFF io_hint_req_0_full expected=0x1 got=%0h",io_hint_req_0_full); errors++; end
if (io_hint_req_0_id !== 4'h0) begin $display("DIFF io_hint_req_0_id expected=0x0 got=%0h",io_hint_req_0_id); errors++; end
if (io_hint_req_1_full !== 1'h1) begin $display("DIFF io_hint_req_1_full expected=0x1 got=%0h",io_hint_req_1_full); errors++; end
if (io_hint_req_1_id !== 4'h0) begin $display("DIFF io_hint_req_1_id expected=0x0 got=%0h",io_hint_req_1_id); errors++; end
if (io_hint_req_2_full !== 1'h1) begin $display("DIFF io_hint_req_2_full expected=0x1 got=%0h",io_hint_req_2_full); errors++; end
if (io_hint_req_2_id !== 4'h0) begin $display("DIFF io_hint_req_2_id expected=0x0 got=%0h",io_hint_req_2_id); errors++; end
if (io_hint_resp_bits_id !== 4'h0) begin $display("DIFF io_hint_resp_bits_id expected=0x0 got=%0h",io_hint_resp_bits_id); errors++; end
if (io_hint_resp_bits_replay_all !== 1'h0) begin $display("DIFF io_hint_resp_bits_replay_all expected=0x0 got=%0h",io_hint_resp_bits_replay_all); errors++; end
if (io_hint_resp_valid !== 1'h0) begin $display("DIFF io_hint_resp_valid expected=0x0 got=%0h",io_hint_resp_valid); errors++; end
if (io_ptw_req_0_bits_s2xlate !== 2'h0) begin $display("DIFF io_ptw_req_0_bits_s2xlate expected=0x0 got=%0h",io_ptw_req_0_bits_s2xlate); errors++; end
if (io_ptw_req_0_bits_vpn !== 38'h3) begin $display("DIFF io_ptw_req_0_bits_vpn expected=0x3 got=%0h",io_ptw_req_0_bits_vpn); errors++; end
if (io_ptw_req_0_valid !== 1'h0) begin $display("DIFF io_ptw_req_0_valid expected=0x0 got=%0h",io_ptw_req_0_valid); errors++; end
if (io_refill !== 1'h0) begin $display("DIFF io_refill expected=0x0 got=%0h",io_refill); errors++; end
clock=1; #2; clock=0; #2;
end
if (errors) $fatal(1,"Port mismatch");
$display("all port differences=%0d",errors); $finish; end endmodule
