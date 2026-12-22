module witness;
bit [0:0] clock;
bit [0:0] reset;
bit [0:0] io_sfence_valid;
bit [0:0] io_csr_satp_changed;
bit [0:0] io_csr_vsatp_changed;
bit [0:0] io_csr_hgatp_changed;
bit [57:0] io_csr_mbmc_BMA;
bit [0:0] io_csr_priv_virt_changed;
bit [0:0] io_mem_req_ready;
wire [0:0] io_mem_req_valid;
wire [47:0] io_mem_req_bits_addr;
wire [3:0] io_mem_req_bits_id;
bit [0:0] io_mem_resp_valid;
bit [3:0] io_mem_resp_bits_id;
bit [511:0] io_mem_resp_bits_value;
bit [0:0] io_mem_req_mask_0;
bit [0:0] io_mem_req_mask_1;
bit [0:0] io_mem_req_mask_2;
bit [0:0] io_mem_req_mask_3;
bit [0:0] io_mem_req_mask_4;
bit [0:0] io_mem_req_mask_5;
bit [0:0] io_mem_req_mask_6;
bit [0:0] io_mem_req_mask_7;
wire [0:0] io_req_ready;
bit [0:0] io_req_valid;
bit [35:0] io_req_bits_bmppn;
bit [2:0] io_req_bits_id;
bit [37:0] io_req_bits_vpn;
bit [1:0] io_req_bits_level;
bit [3:0] io_req_bits_way_info;
bit [0:0] io_req_bits_hptw_bypassed;
bit [1:0] io_req_bits_s2xlate;
bit [0:0] io_req_bits_n;
bit [0:0] io_resp_ready;
wire [0:0] io_resp_valid;
wire [0:0] io_resp_bits_cf;
wire [0:0] io_resp_bits_cfs_0;
wire [0:0] io_resp_bits_cfs_1;
wire [0:0] io_resp_bits_cfs_2;
wire [0:0] io_resp_bits_cfs_3;
wire [0:0] io_resp_bits_cfs_4;
wire [0:0] io_resp_bits_cfs_5;
wire [0:0] io_resp_bits_cfs_6;
wire [0:0] io_resp_bits_cfs_7;
wire [2:0] io_resp_bits_id;
wire [47:0] io_pmp_req_bits_addr;
bit [0:0] io_pmp_resp_ld;
bit [0:0] io_pmp_resp_mmio;
bit [0:0] io_wakeup_ready;
wire [0:0] io_wakeup_valid;
wire [5:0] io_wakeup_bits_setIndex;
wire [37:0] io_wakeup_bits_tag;
wire [3:0] io_wakeup_bits_way_info;
wire [2:0] io_wakeup_bits_pte_index;
wire [0:0] io_wakeup_bits_check_success;
wire [1:0] io_wakeup_bits_s2xlate;
bit [0:0] io_cache_req_ready;
wire [0:0] io_cache_req_valid;
wire [7:0] io_cache_req_bits_order;
wire [35:0] io_cache_req_bits_tag;
wire [0:0] io_cache_resp_ready;
bit [0:0] io_cache_resp_valid;
bit [0:0] io_cache_resp_bits_hit;
bit [0:0] io_cache_resp_bits_cfs_0;
bit [0:0] io_cache_resp_bits_cfs_1;
bit [0:0] io_cache_resp_bits_cfs_2;
bit [0:0] io_cache_resp_bits_cfs_3;
bit [0:0] io_cache_resp_bits_cfs_4;
bit [0:0] io_cache_resp_bits_cfs_5;
bit [0:0] io_cache_resp_bits_cfs_6;
bit [0:0] io_cache_resp_bits_cfs_7;
bit [7:0] io_cache_resp_bits_order;
wire [0:0] io_refill_valid;
wire [35:0] io_refill_bits_tag;
wire [63:0] io_refill_bits_data;
Bitmap dut(.*);
integer errors=0;
initial begin
if ($test$plusargs("case0")) begin
$display("CASE p0_goal_keep_valid");
io_cache_req_ready=1'h0;
io_cache_resp_bits_cfs_0=1'h0;
io_cache_resp_bits_cfs_1=1'h0;
io_cache_resp_bits_cfs_2=1'h0;
io_cache_resp_bits_cfs_3=1'h0;
io_cache_resp_bits_cfs_4=1'h0;
io_cache_resp_bits_cfs_5=1'h0;
io_cache_resp_bits_cfs_6=1'h0;
io_cache_resp_bits_cfs_7=1'h0;
io_cache_resp_bits_hit=1'h0;
io_cache_resp_bits_order=8'h0;
io_cache_resp_valid=1'h0;
io_csr_hgatp_changed=1'h0;
io_csr_mbmc_BMA=58'h0;
io_csr_priv_virt_changed=1'h0;
io_csr_satp_changed=1'h0;
io_csr_vsatp_changed=1'h0;
io_mem_req_mask_0=1'h0;
io_mem_req_mask_1=1'h0;
io_mem_req_mask_2=1'h0;
io_mem_req_mask_3=1'h0;
io_mem_req_mask_4=1'h0;
io_mem_req_mask_5=1'h0;
io_mem_req_mask_6=1'h0;
io_mem_req_mask_7=1'h0;
io_mem_req_ready=1'h0;
io_mem_resp_bits_id=4'h0;
io_mem_resp_bits_value=512'h0;
io_mem_resp_valid=1'h0;
io_pmp_resp_ld=1'h0;
io_pmp_resp_mmio=1'h0;
io_req_bits_bmppn=36'h0;
io_req_bits_hptw_bypassed=1'h0;
io_req_bits_id=3'h0;
io_req_bits_level=2'h0;
io_req_bits_n=1'h0;
io_req_bits_s2xlate=2'h0;
io_req_bits_vpn=38'h0;
io_req_bits_way_info=4'h0;
io_req_valid=1'h0;
io_resp_ready=1'h0;
io_sfence_valid=1'h0;
io_wakeup_ready=1'h0;
reset=1'h1;
#2;
$display("t=0 io_sfence_valid=%0h io_wakeup_ready=%0h io_resp_ready=%0h io_resp_valid=%0h io_resp_bits_id=%0h",io_sfence_valid,io_wakeup_ready,io_resp_ready,io_resp_valid,io_resp_bits_id);
if (io_cache_req_bits_order !== 8'h7) begin $display("DIFF io_cache_req_bits_order expected=0x7 got=%0h",io_cache_req_bits_order); errors++; end
if (io_cache_req_bits_tag !== 36'h0) begin $display("DIFF io_cache_req_bits_tag expected=0x0 got=%0h",io_cache_req_bits_tag); errors++; end
if (io_cache_req_valid !== 1'h0) begin $display("DIFF io_cache_req_valid expected=0x0 got=%0h",io_cache_req_valid); errors++; end
if (io_cache_resp_ready !== 1'h0) begin $display("DIFF io_cache_resp_ready expected=0x0 got=%0h",io_cache_resp_ready); errors++; end
if (io_mem_req_bits_addr !== 48'h0) begin $display("DIFF io_mem_req_bits_addr expected=0x0 got=%0h",io_mem_req_bits_addr); errors++; end
if (io_mem_req_bits_id !== 4'hf) begin $display("DIFF io_mem_req_bits_id expected=0xf got=%0h",io_mem_req_bits_id); errors++; end
if (io_mem_req_valid !== 1'h0) begin $display("DIFF io_mem_req_valid expected=0x0 got=%0h",io_mem_req_valid); errors++; end
if (io_pmp_req_bits_addr !== 48'h0) begin $display("DIFF io_pmp_req_bits_addr expected=0x0 got=%0h",io_pmp_req_bits_addr); errors++; end
if (io_refill_bits_data !== 64'h0) begin $display("DIFF io_refill_bits_data expected=0x0 got=%0h",io_refill_bits_data); errors++; end
if (io_refill_bits_tag !== 36'h0) begin $display("DIFF io_refill_bits_tag expected=0x0 got=%0h",io_refill_bits_tag); errors++; end
if (io_refill_valid !== 1'h0) begin $display("DIFF io_refill_valid expected=0x0 got=%0h",io_refill_valid); errors++; end
if (io_req_ready !== 1'h1) begin $display("DIFF io_req_ready expected=0x1 got=%0h",io_req_ready); errors++; end
if (io_resp_bits_cf !== 1'h0) begin $display("DIFF io_resp_bits_cf expected=0x0 got=%0h",io_resp_bits_cf); errors++; end
if (io_resp_bits_cfs_0 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_0 expected=0x0 got=%0h",io_resp_bits_cfs_0); errors++; end
if (io_resp_bits_cfs_1 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_1 expected=0x0 got=%0h",io_resp_bits_cfs_1); errors++; end
if (io_resp_bits_cfs_2 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_2 expected=0x0 got=%0h",io_resp_bits_cfs_2); errors++; end
if (io_resp_bits_cfs_3 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_3 expected=0x0 got=%0h",io_resp_bits_cfs_3); errors++; end
if (io_resp_bits_cfs_4 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_4 expected=0x0 got=%0h",io_resp_bits_cfs_4); errors++; end
if (io_resp_bits_cfs_5 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_5 expected=0x0 got=%0h",io_resp_bits_cfs_5); errors++; end
if (io_resp_bits_cfs_6 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_6 expected=0x0 got=%0h",io_resp_bits_cfs_6); errors++; end
if (io_resp_bits_cfs_7 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_7 expected=0x0 got=%0h",io_resp_bits_cfs_7); errors++; end
if (io_resp_bits_id !== 3'h0) begin $display("DIFF io_resp_bits_id expected=0x0 got=%0h",io_resp_bits_id); errors++; end
if (io_resp_valid !== 1'h0) begin $display("DIFF io_resp_valid expected=0x0 got=%0h",io_resp_valid); errors++; end
if (io_wakeup_bits_check_success !== 1'h0) begin $display("DIFF io_wakeup_bits_check_success expected=0x0 got=%0h",io_wakeup_bits_check_success); errors++; end
if (io_wakeup_bits_pte_index !== 3'h0) begin $display("DIFF io_wakeup_bits_pte_index expected=0x0 got=%0h",io_wakeup_bits_pte_index); errors++; end
if (io_wakeup_bits_s2xlate !== 2'h0) begin $display("DIFF io_wakeup_bits_s2xlate expected=0x0 got=%0h",io_wakeup_bits_s2xlate); errors++; end
if (io_wakeup_bits_setIndex !== 6'h0) begin $display("DIFF io_wakeup_bits_setIndex expected=0x0 got=%0h",io_wakeup_bits_setIndex); errors++; end
if (io_wakeup_bits_tag !== 38'h0) begin $display("DIFF io_wakeup_bits_tag expected=0x0 got=%0h",io_wakeup_bits_tag); errors++; end
if (io_wakeup_bits_way_info !== 4'h0) begin $display("DIFF io_wakeup_bits_way_info expected=0x0 got=%0h",io_wakeup_bits_way_info); errors++; end
if (io_wakeup_valid !== 1'h0) begin $display("DIFF io_wakeup_valid expected=0x0 got=%0h",io_wakeup_valid); errors++; end
clock=1; #2; clock=0; #2;
io_cache_req_ready=1'h0;
io_cache_resp_bits_cfs_0=1'h0;
io_cache_resp_bits_cfs_1=1'h0;
io_cache_resp_bits_cfs_2=1'h0;
io_cache_resp_bits_cfs_3=1'h0;
io_cache_resp_bits_cfs_4=1'h0;
io_cache_resp_bits_cfs_5=1'h0;
io_cache_resp_bits_cfs_6=1'h0;
io_cache_resp_bits_cfs_7=1'h0;
io_cache_resp_bits_hit=1'h0;
io_cache_resp_bits_order=8'h0;
io_cache_resp_valid=1'h0;
io_csr_hgatp_changed=1'h0;
io_csr_mbmc_BMA=58'h0;
io_csr_priv_virt_changed=1'h0;
io_csr_satp_changed=1'h0;
io_csr_vsatp_changed=1'h0;
io_mem_req_mask_0=1'h0;
io_mem_req_mask_1=1'h0;
io_mem_req_mask_2=1'h0;
io_mem_req_mask_3=1'h0;
io_mem_req_mask_4=1'h0;
io_mem_req_mask_5=1'h0;
io_mem_req_mask_6=1'h0;
io_mem_req_mask_7=1'h0;
io_mem_req_ready=1'h0;
io_mem_resp_bits_id=4'h0;
io_mem_resp_bits_value=512'h0;
io_mem_resp_valid=1'h0;
io_pmp_resp_ld=1'h0;
io_pmp_resp_mmio=1'h0;
io_req_bits_bmppn=36'h0;
io_req_bits_hptw_bypassed=1'h0;
io_req_bits_id=3'h0;
io_req_bits_level=2'h0;
io_req_bits_n=1'h0;
io_req_bits_s2xlate=2'h0;
io_req_bits_vpn=38'h0;
io_req_bits_way_info=4'h0;
io_req_valid=1'h0;
io_resp_ready=1'h0;
io_sfence_valid=1'h0;
io_wakeup_ready=1'h0;
reset=1'h0;
#2;
$display("t=1 io_sfence_valid=%0h io_wakeup_ready=%0h io_resp_ready=%0h io_resp_valid=%0h io_resp_bits_id=%0h",io_sfence_valid,io_wakeup_ready,io_resp_ready,io_resp_valid,io_resp_bits_id);
if (io_cache_req_bits_order !== 8'h7) begin $display("DIFF io_cache_req_bits_order expected=0x7 got=%0h",io_cache_req_bits_order); errors++; end
if (io_cache_req_bits_tag !== 36'h0) begin $display("DIFF io_cache_req_bits_tag expected=0x0 got=%0h",io_cache_req_bits_tag); errors++; end
if (io_cache_req_valid !== 1'h0) begin $display("DIFF io_cache_req_valid expected=0x0 got=%0h",io_cache_req_valid); errors++; end
if (io_cache_resp_ready !== 1'h0) begin $display("DIFF io_cache_resp_ready expected=0x0 got=%0h",io_cache_resp_ready); errors++; end
if (io_mem_req_bits_addr !== 48'h0) begin $display("DIFF io_mem_req_bits_addr expected=0x0 got=%0h",io_mem_req_bits_addr); errors++; end
if (io_mem_req_bits_id !== 4'hf) begin $display("DIFF io_mem_req_bits_id expected=0xf got=%0h",io_mem_req_bits_id); errors++; end
if (io_mem_req_valid !== 1'h0) begin $display("DIFF io_mem_req_valid expected=0x0 got=%0h",io_mem_req_valid); errors++; end
if (io_pmp_req_bits_addr !== 48'h0) begin $display("DIFF io_pmp_req_bits_addr expected=0x0 got=%0h",io_pmp_req_bits_addr); errors++; end
if (io_refill_bits_data !== 64'h0) begin $display("DIFF io_refill_bits_data expected=0x0 got=%0h",io_refill_bits_data); errors++; end
if (io_refill_bits_tag !== 36'h0) begin $display("DIFF io_refill_bits_tag expected=0x0 got=%0h",io_refill_bits_tag); errors++; end
if (io_refill_valid !== 1'h0) begin $display("DIFF io_refill_valid expected=0x0 got=%0h",io_refill_valid); errors++; end
if (io_req_ready !== 1'h1) begin $display("DIFF io_req_ready expected=0x1 got=%0h",io_req_ready); errors++; end
if (io_resp_bits_cf !== 1'h0) begin $display("DIFF io_resp_bits_cf expected=0x0 got=%0h",io_resp_bits_cf); errors++; end
if (io_resp_bits_cfs_0 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_0 expected=0x0 got=%0h",io_resp_bits_cfs_0); errors++; end
if (io_resp_bits_cfs_1 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_1 expected=0x0 got=%0h",io_resp_bits_cfs_1); errors++; end
if (io_resp_bits_cfs_2 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_2 expected=0x0 got=%0h",io_resp_bits_cfs_2); errors++; end
if (io_resp_bits_cfs_3 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_3 expected=0x0 got=%0h",io_resp_bits_cfs_3); errors++; end
if (io_resp_bits_cfs_4 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_4 expected=0x0 got=%0h",io_resp_bits_cfs_4); errors++; end
if (io_resp_bits_cfs_5 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_5 expected=0x0 got=%0h",io_resp_bits_cfs_5); errors++; end
if (io_resp_bits_cfs_6 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_6 expected=0x0 got=%0h",io_resp_bits_cfs_6); errors++; end
if (io_resp_bits_cfs_7 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_7 expected=0x0 got=%0h",io_resp_bits_cfs_7); errors++; end
if (io_resp_bits_id !== 3'h0) begin $display("DIFF io_resp_bits_id expected=0x0 got=%0h",io_resp_bits_id); errors++; end
if (io_resp_valid !== 1'h0) begin $display("DIFF io_resp_valid expected=0x0 got=%0h",io_resp_valid); errors++; end
if (io_wakeup_bits_check_success !== 1'h0) begin $display("DIFF io_wakeup_bits_check_success expected=0x0 got=%0h",io_wakeup_bits_check_success); errors++; end
if (io_wakeup_bits_pte_index !== 3'h0) begin $display("DIFF io_wakeup_bits_pte_index expected=0x0 got=%0h",io_wakeup_bits_pte_index); errors++; end
if (io_wakeup_bits_s2xlate !== 2'h0) begin $display("DIFF io_wakeup_bits_s2xlate expected=0x0 got=%0h",io_wakeup_bits_s2xlate); errors++; end
if (io_wakeup_bits_setIndex !== 6'h0) begin $display("DIFF io_wakeup_bits_setIndex expected=0x0 got=%0h",io_wakeup_bits_setIndex); errors++; end
if (io_wakeup_bits_tag !== 38'h0) begin $display("DIFF io_wakeup_bits_tag expected=0x0 got=%0h",io_wakeup_bits_tag); errors++; end
if (io_wakeup_bits_way_info !== 4'h0) begin $display("DIFF io_wakeup_bits_way_info expected=0x0 got=%0h",io_wakeup_bits_way_info); errors++; end
if (io_wakeup_valid !== 1'h0) begin $display("DIFF io_wakeup_valid expected=0x0 got=%0h",io_wakeup_valid); errors++; end
clock=1; #2; clock=0; #2;
io_cache_req_ready=1'h0;
io_cache_resp_bits_cfs_0=1'h0;
io_cache_resp_bits_cfs_1=1'h0;
io_cache_resp_bits_cfs_2=1'h0;
io_cache_resp_bits_cfs_3=1'h0;
io_cache_resp_bits_cfs_4=1'h0;
io_cache_resp_bits_cfs_5=1'h0;
io_cache_resp_bits_cfs_6=1'h0;
io_cache_resp_bits_cfs_7=1'h0;
io_cache_resp_bits_hit=1'h0;
io_cache_resp_bits_order=8'h0;
io_cache_resp_valid=1'h0;
io_csr_hgatp_changed=1'h0;
io_csr_mbmc_BMA=58'h0;
io_csr_priv_virt_changed=1'h0;
io_csr_satp_changed=1'h0;
io_csr_vsatp_changed=1'h0;
io_mem_req_mask_0=1'h0;
io_mem_req_mask_1=1'h0;
io_mem_req_mask_2=1'h0;
io_mem_req_mask_3=1'h0;
io_mem_req_mask_4=1'h0;
io_mem_req_mask_5=1'h0;
io_mem_req_mask_6=1'h0;
io_mem_req_mask_7=1'h0;
io_mem_req_ready=1'h0;
io_mem_resp_bits_id=4'h0;
io_mem_resp_bits_value=512'h0;
io_mem_resp_valid=1'h0;
io_pmp_resp_ld=1'h0;
io_pmp_resp_mmio=1'h0;
io_req_bits_bmppn=36'h5;
io_req_bits_hptw_bypassed=1'h0;
io_req_bits_id=3'h3;
io_req_bits_level=2'h0;
io_req_bits_n=1'h0;
io_req_bits_s2xlate=2'h2;
io_req_bits_vpn=38'h12ab;
io_req_bits_way_info=4'h9;
io_req_valid=1'h1;
io_resp_ready=1'h0;
io_sfence_valid=1'h0;
io_wakeup_ready=1'h0;
reset=1'h0;
#2;
$display("t=2 io_sfence_valid=%0h io_wakeup_ready=%0h io_resp_ready=%0h io_resp_valid=%0h io_resp_bits_id=%0h",io_sfence_valid,io_wakeup_ready,io_resp_ready,io_resp_valid,io_resp_bits_id);
if (io_cache_req_bits_order !== 8'h7) begin $display("DIFF io_cache_req_bits_order expected=0x7 got=%0h",io_cache_req_bits_order); errors++; end
if (io_cache_req_bits_tag !== 36'h0) begin $display("DIFF io_cache_req_bits_tag expected=0x0 got=%0h",io_cache_req_bits_tag); errors++; end
if (io_cache_req_valid !== 1'h0) begin $display("DIFF io_cache_req_valid expected=0x0 got=%0h",io_cache_req_valid); errors++; end
if (io_cache_resp_ready !== 1'h0) begin $display("DIFF io_cache_resp_ready expected=0x0 got=%0h",io_cache_resp_ready); errors++; end
if (io_mem_req_bits_addr !== 48'h0) begin $display("DIFF io_mem_req_bits_addr expected=0x0 got=%0h",io_mem_req_bits_addr); errors++; end
if (io_mem_req_bits_id !== 4'hf) begin $display("DIFF io_mem_req_bits_id expected=0xf got=%0h",io_mem_req_bits_id); errors++; end
if (io_mem_req_valid !== 1'h0) begin $display("DIFF io_mem_req_valid expected=0x0 got=%0h",io_mem_req_valid); errors++; end
if (io_pmp_req_bits_addr !== 48'h0) begin $display("DIFF io_pmp_req_bits_addr expected=0x0 got=%0h",io_pmp_req_bits_addr); errors++; end
if (io_refill_bits_data !== 64'h0) begin $display("DIFF io_refill_bits_data expected=0x0 got=%0h",io_refill_bits_data); errors++; end
if (io_refill_bits_tag !== 36'h0) begin $display("DIFF io_refill_bits_tag expected=0x0 got=%0h",io_refill_bits_tag); errors++; end
if (io_refill_valid !== 1'h0) begin $display("DIFF io_refill_valid expected=0x0 got=%0h",io_refill_valid); errors++; end
if (io_req_ready !== 1'h1) begin $display("DIFF io_req_ready expected=0x1 got=%0h",io_req_ready); errors++; end
if (io_resp_bits_cf !== 1'h0) begin $display("DIFF io_resp_bits_cf expected=0x0 got=%0h",io_resp_bits_cf); errors++; end
if (io_resp_bits_cfs_0 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_0 expected=0x0 got=%0h",io_resp_bits_cfs_0); errors++; end
if (io_resp_bits_cfs_1 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_1 expected=0x0 got=%0h",io_resp_bits_cfs_1); errors++; end
if (io_resp_bits_cfs_2 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_2 expected=0x0 got=%0h",io_resp_bits_cfs_2); errors++; end
if (io_resp_bits_cfs_3 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_3 expected=0x0 got=%0h",io_resp_bits_cfs_3); errors++; end
if (io_resp_bits_cfs_4 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_4 expected=0x0 got=%0h",io_resp_bits_cfs_4); errors++; end
if (io_resp_bits_cfs_5 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_5 expected=0x0 got=%0h",io_resp_bits_cfs_5); errors++; end
if (io_resp_bits_cfs_6 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_6 expected=0x0 got=%0h",io_resp_bits_cfs_6); errors++; end
if (io_resp_bits_cfs_7 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_7 expected=0x0 got=%0h",io_resp_bits_cfs_7); errors++; end
if (io_resp_bits_id !== 3'h0) begin $display("DIFF io_resp_bits_id expected=0x0 got=%0h",io_resp_bits_id); errors++; end
if (io_resp_valid !== 1'h0) begin $display("DIFF io_resp_valid expected=0x0 got=%0h",io_resp_valid); errors++; end
if (io_wakeup_bits_check_success !== 1'h0) begin $display("DIFF io_wakeup_bits_check_success expected=0x0 got=%0h",io_wakeup_bits_check_success); errors++; end
if (io_wakeup_bits_pte_index !== 3'h0) begin $display("DIFF io_wakeup_bits_pte_index expected=0x0 got=%0h",io_wakeup_bits_pte_index); errors++; end
if (io_wakeup_bits_s2xlate !== 2'h0) begin $display("DIFF io_wakeup_bits_s2xlate expected=0x0 got=%0h",io_wakeup_bits_s2xlate); errors++; end
if (io_wakeup_bits_setIndex !== 6'h0) begin $display("DIFF io_wakeup_bits_setIndex expected=0x0 got=%0h",io_wakeup_bits_setIndex); errors++; end
if (io_wakeup_bits_tag !== 38'h0) begin $display("DIFF io_wakeup_bits_tag expected=0x0 got=%0h",io_wakeup_bits_tag); errors++; end
if (io_wakeup_bits_way_info !== 4'h0) begin $display("DIFF io_wakeup_bits_way_info expected=0x0 got=%0h",io_wakeup_bits_way_info); errors++; end
if (io_wakeup_valid !== 1'h0) begin $display("DIFF io_wakeup_valid expected=0x0 got=%0h",io_wakeup_valid); errors++; end
clock=1; #2; clock=0; #2;
io_cache_req_ready=1'h0;
io_cache_resp_bits_cfs_0=1'h0;
io_cache_resp_bits_cfs_1=1'h0;
io_cache_resp_bits_cfs_2=1'h0;
io_cache_resp_bits_cfs_3=1'h0;
io_cache_resp_bits_cfs_4=1'h0;
io_cache_resp_bits_cfs_5=1'h0;
io_cache_resp_bits_cfs_6=1'h0;
io_cache_resp_bits_cfs_7=1'h0;
io_cache_resp_bits_hit=1'h0;
io_cache_resp_bits_order=8'h0;
io_cache_resp_valid=1'h0;
io_csr_hgatp_changed=1'h0;
io_csr_mbmc_BMA=58'h0;
io_csr_priv_virt_changed=1'h0;
io_csr_satp_changed=1'h0;
io_csr_vsatp_changed=1'h0;
io_mem_req_mask_0=1'h0;
io_mem_req_mask_1=1'h0;
io_mem_req_mask_2=1'h0;
io_mem_req_mask_3=1'h0;
io_mem_req_mask_4=1'h0;
io_mem_req_mask_5=1'h0;
io_mem_req_mask_6=1'h0;
io_mem_req_mask_7=1'h0;
io_mem_req_ready=1'h0;
io_mem_resp_bits_id=4'h0;
io_mem_resp_bits_value=512'h0;
io_mem_resp_valid=1'h0;
io_pmp_resp_ld=1'h1;
io_pmp_resp_mmio=1'h0;
io_req_bits_bmppn=36'h0;
io_req_bits_hptw_bypassed=1'h0;
io_req_bits_id=3'h0;
io_req_bits_level=2'h0;
io_req_bits_n=1'h0;
io_req_bits_s2xlate=2'h0;
io_req_bits_vpn=38'h0;
io_req_bits_way_info=4'h0;
io_req_valid=1'h0;
io_resp_ready=1'h0;
io_sfence_valid=1'h0;
io_wakeup_ready=1'h0;
reset=1'h0;
#2;
$display("t=3 io_sfence_valid=%0h io_wakeup_ready=%0h io_resp_ready=%0h io_resp_valid=%0h io_resp_bits_id=%0h",io_sfence_valid,io_wakeup_ready,io_resp_ready,io_resp_valid,io_resp_bits_id);
if (io_cache_req_bits_order !== 8'h7) begin $display("DIFF io_cache_req_bits_order expected=0x7 got=%0h",io_cache_req_bits_order); errors++; end
if (io_cache_req_bits_tag !== 36'h0) begin $display("DIFF io_cache_req_bits_tag expected=0x0 got=%0h",io_cache_req_bits_tag); errors++; end
if (io_cache_req_valid !== 1'h0) begin $display("DIFF io_cache_req_valid expected=0x0 got=%0h",io_cache_req_valid); errors++; end
if (io_cache_resp_ready !== 1'h0) begin $display("DIFF io_cache_resp_ready expected=0x0 got=%0h",io_cache_resp_ready); errors++; end
if (io_mem_req_bits_addr !== 48'h0) begin $display("DIFF io_mem_req_bits_addr expected=0x0 got=%0h",io_mem_req_bits_addr); errors++; end
if (io_mem_req_bits_id !== 4'hf) begin $display("DIFF io_mem_req_bits_id expected=0xf got=%0h",io_mem_req_bits_id); errors++; end
if (io_mem_req_valid !== 1'h0) begin $display("DIFF io_mem_req_valid expected=0x0 got=%0h",io_mem_req_valid); errors++; end
if (io_pmp_req_bits_addr !== 48'h0) begin $display("DIFF io_pmp_req_bits_addr expected=0x0 got=%0h",io_pmp_req_bits_addr); errors++; end
if (io_refill_bits_data !== 64'h0) begin $display("DIFF io_refill_bits_data expected=0x0 got=%0h",io_refill_bits_data); errors++; end
if (io_refill_bits_tag !== 36'h0) begin $display("DIFF io_refill_bits_tag expected=0x0 got=%0h",io_refill_bits_tag); errors++; end
if (io_refill_valid !== 1'h0) begin $display("DIFF io_refill_valid expected=0x0 got=%0h",io_refill_valid); errors++; end
if (io_req_ready !== 1'h1) begin $display("DIFF io_req_ready expected=0x1 got=%0h",io_req_ready); errors++; end
if (io_resp_bits_cf !== 1'h0) begin $display("DIFF io_resp_bits_cf expected=0x0 got=%0h",io_resp_bits_cf); errors++; end
if (io_resp_bits_cfs_0 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_0 expected=0x0 got=%0h",io_resp_bits_cfs_0); errors++; end
if (io_resp_bits_cfs_1 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_1 expected=0x0 got=%0h",io_resp_bits_cfs_1); errors++; end
if (io_resp_bits_cfs_2 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_2 expected=0x0 got=%0h",io_resp_bits_cfs_2); errors++; end
if (io_resp_bits_cfs_3 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_3 expected=0x0 got=%0h",io_resp_bits_cfs_3); errors++; end
if (io_resp_bits_cfs_4 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_4 expected=0x0 got=%0h",io_resp_bits_cfs_4); errors++; end
if (io_resp_bits_cfs_5 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_5 expected=0x0 got=%0h",io_resp_bits_cfs_5); errors++; end
if (io_resp_bits_cfs_6 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_6 expected=0x0 got=%0h",io_resp_bits_cfs_6); errors++; end
if (io_resp_bits_cfs_7 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_7 expected=0x0 got=%0h",io_resp_bits_cfs_7); errors++; end
if (io_resp_bits_id !== 3'h0) begin $display("DIFF io_resp_bits_id expected=0x0 got=%0h",io_resp_bits_id); errors++; end
if (io_resp_valid !== 1'h0) begin $display("DIFF io_resp_valid expected=0x0 got=%0h",io_resp_valid); errors++; end
if (io_wakeup_bits_check_success !== 1'h0) begin $display("DIFF io_wakeup_bits_check_success expected=0x0 got=%0h",io_wakeup_bits_check_success); errors++; end
if (io_wakeup_bits_pte_index !== 3'h0) begin $display("DIFF io_wakeup_bits_pte_index expected=0x0 got=%0h",io_wakeup_bits_pte_index); errors++; end
if (io_wakeup_bits_s2xlate !== 2'h0) begin $display("DIFF io_wakeup_bits_s2xlate expected=0x0 got=%0h",io_wakeup_bits_s2xlate); errors++; end
if (io_wakeup_bits_setIndex !== 6'h0) begin $display("DIFF io_wakeup_bits_setIndex expected=0x0 got=%0h",io_wakeup_bits_setIndex); errors++; end
if (io_wakeup_bits_tag !== 38'h0) begin $display("DIFF io_wakeup_bits_tag expected=0x0 got=%0h",io_wakeup_bits_tag); errors++; end
if (io_wakeup_bits_way_info !== 4'h0) begin $display("DIFF io_wakeup_bits_way_info expected=0x0 got=%0h",io_wakeup_bits_way_info); errors++; end
if (io_wakeup_valid !== 1'h0) begin $display("DIFF io_wakeup_valid expected=0x0 got=%0h",io_wakeup_valid); errors++; end
clock=1; #2; clock=0; #2;
io_cache_req_ready=1'h0;
io_cache_resp_bits_cfs_0=1'h0;
io_cache_resp_bits_cfs_1=1'h0;
io_cache_resp_bits_cfs_2=1'h0;
io_cache_resp_bits_cfs_3=1'h0;
io_cache_resp_bits_cfs_4=1'h0;
io_cache_resp_bits_cfs_5=1'h0;
io_cache_resp_bits_cfs_6=1'h0;
io_cache_resp_bits_cfs_7=1'h0;
io_cache_resp_bits_hit=1'h0;
io_cache_resp_bits_order=8'h0;
io_cache_resp_valid=1'h0;
io_csr_hgatp_changed=1'h0;
io_csr_mbmc_BMA=58'h0;
io_csr_priv_virt_changed=1'h0;
io_csr_satp_changed=1'h0;
io_csr_vsatp_changed=1'h0;
io_mem_req_mask_0=1'h0;
io_mem_req_mask_1=1'h0;
io_mem_req_mask_2=1'h0;
io_mem_req_mask_3=1'h0;
io_mem_req_mask_4=1'h0;
io_mem_req_mask_5=1'h0;
io_mem_req_mask_6=1'h0;
io_mem_req_mask_7=1'h0;
io_mem_req_ready=1'h0;
io_mem_resp_bits_id=4'h0;
io_mem_resp_bits_value=512'h0;
io_mem_resp_valid=1'h0;
io_pmp_resp_ld=1'h0;
io_pmp_resp_mmio=1'h0;
io_req_bits_bmppn=36'h0;
io_req_bits_hptw_bypassed=1'h0;
io_req_bits_id=3'h0;
io_req_bits_level=2'h0;
io_req_bits_n=1'h0;
io_req_bits_s2xlate=2'h0;
io_req_bits_vpn=38'h0;
io_req_bits_way_info=4'h0;
io_req_valid=1'h0;
io_resp_ready=1'h0;
io_sfence_valid=1'h0;
io_wakeup_ready=1'h0;
reset=1'h0;
#2;
$display("t=4 io_sfence_valid=%0h io_wakeup_ready=%0h io_resp_ready=%0h io_resp_valid=%0h io_resp_bits_id=%0h",io_sfence_valid,io_wakeup_ready,io_resp_ready,io_resp_valid,io_resp_bits_id);
if (io_cache_req_bits_order !== 8'h7) begin $display("DIFF io_cache_req_bits_order expected=0x7 got=%0h",io_cache_req_bits_order); errors++; end
if (io_cache_req_bits_tag !== 36'h0) begin $display("DIFF io_cache_req_bits_tag expected=0x0 got=%0h",io_cache_req_bits_tag); errors++; end
if (io_cache_req_valid !== 1'h0) begin $display("DIFF io_cache_req_valid expected=0x0 got=%0h",io_cache_req_valid); errors++; end
if (io_cache_resp_ready !== 1'h0) begin $display("DIFF io_cache_resp_ready expected=0x0 got=%0h",io_cache_resp_ready); errors++; end
if (io_mem_req_bits_addr !== 48'h0) begin $display("DIFF io_mem_req_bits_addr expected=0x0 got=%0h",io_mem_req_bits_addr); errors++; end
if (io_mem_req_bits_id !== 4'hf) begin $display("DIFF io_mem_req_bits_id expected=0xf got=%0h",io_mem_req_bits_id); errors++; end
if (io_mem_req_valid !== 1'h0) begin $display("DIFF io_mem_req_valid expected=0x0 got=%0h",io_mem_req_valid); errors++; end
if (io_pmp_req_bits_addr !== 48'h0) begin $display("DIFF io_pmp_req_bits_addr expected=0x0 got=%0h",io_pmp_req_bits_addr); errors++; end
if (io_refill_bits_data !== 64'h0) begin $display("DIFF io_refill_bits_data expected=0x0 got=%0h",io_refill_bits_data); errors++; end
if (io_refill_bits_tag !== 36'h5) begin $display("DIFF io_refill_bits_tag expected=0x5 got=%0h",io_refill_bits_tag); errors++; end
if (io_refill_valid !== 1'h1) begin $display("DIFF io_refill_valid expected=0x1 got=%0h",io_refill_valid); errors++; end
if (io_req_ready !== 1'h1) begin $display("DIFF io_req_ready expected=0x1 got=%0h",io_req_ready); errors++; end
if (io_resp_bits_cf !== 1'h1) begin $display("DIFF io_resp_bits_cf expected=0x1 got=%0h",io_resp_bits_cf); errors++; end
if (io_resp_bits_cfs_0 !== 1'h1) begin $display("DIFF io_resp_bits_cfs_0 expected=0x1 got=%0h",io_resp_bits_cfs_0); errors++; end
if (io_resp_bits_cfs_1 !== 1'h1) begin $display("DIFF io_resp_bits_cfs_1 expected=0x1 got=%0h",io_resp_bits_cfs_1); errors++; end
if (io_resp_bits_cfs_2 !== 1'h1) begin $display("DIFF io_resp_bits_cfs_2 expected=0x1 got=%0h",io_resp_bits_cfs_2); errors++; end
if (io_resp_bits_cfs_3 !== 1'h1) begin $display("DIFF io_resp_bits_cfs_3 expected=0x1 got=%0h",io_resp_bits_cfs_3); errors++; end
if (io_resp_bits_cfs_4 !== 1'h1) begin $display("DIFF io_resp_bits_cfs_4 expected=0x1 got=%0h",io_resp_bits_cfs_4); errors++; end
if (io_resp_bits_cfs_5 !== 1'h1) begin $display("DIFF io_resp_bits_cfs_5 expected=0x1 got=%0h",io_resp_bits_cfs_5); errors++; end
if (io_resp_bits_cfs_6 !== 1'h1) begin $display("DIFF io_resp_bits_cfs_6 expected=0x1 got=%0h",io_resp_bits_cfs_6); errors++; end
if (io_resp_bits_cfs_7 !== 1'h1) begin $display("DIFF io_resp_bits_cfs_7 expected=0x1 got=%0h",io_resp_bits_cfs_7); errors++; end
if (io_resp_bits_id !== 3'h3) begin $display("DIFF io_resp_bits_id expected=0x3 got=%0h",io_resp_bits_id); errors++; end
if (io_resp_valid !== 1'h1) begin $display("DIFF io_resp_valid expected=0x1 got=%0h",io_resp_valid); errors++; end
if (io_wakeup_bits_check_success !== 1'h0) begin $display("DIFF io_wakeup_bits_check_success expected=0x0 got=%0h",io_wakeup_bits_check_success); errors++; end
if (io_wakeup_bits_pte_index !== 3'h3) begin $display("DIFF io_wakeup_bits_pte_index expected=0x3 got=%0h",io_wakeup_bits_pte_index); errors++; end
if (io_wakeup_bits_s2xlate !== 2'h2) begin $display("DIFF io_wakeup_bits_s2xlate expected=0x2 got=%0h",io_wakeup_bits_s2xlate); errors++; end
if (io_wakeup_bits_setIndex !== 6'h15) begin $display("DIFF io_wakeup_bits_setIndex expected=0x15 got=%0h",io_wakeup_bits_setIndex); errors++; end
if (io_wakeup_bits_tag !== 38'h12ab) begin $display("DIFF io_wakeup_bits_tag expected=0x12ab got=%0h",io_wakeup_bits_tag); errors++; end
if (io_wakeup_bits_way_info !== 4'h9) begin $display("DIFF io_wakeup_bits_way_info expected=0x9 got=%0h",io_wakeup_bits_way_info); errors++; end
if (io_wakeup_valid !== 1'h1) begin $display("DIFF io_wakeup_valid expected=0x1 got=%0h",io_wakeup_valid); errors++; end
clock=1; #2; clock=0; #2;
io_cache_req_ready=1'h0;
io_cache_resp_bits_cfs_0=1'h0;
io_cache_resp_bits_cfs_1=1'h0;
io_cache_resp_bits_cfs_2=1'h0;
io_cache_resp_bits_cfs_3=1'h0;
io_cache_resp_bits_cfs_4=1'h0;
io_cache_resp_bits_cfs_5=1'h0;
io_cache_resp_bits_cfs_6=1'h0;
io_cache_resp_bits_cfs_7=1'h0;
io_cache_resp_bits_hit=1'h0;
io_cache_resp_bits_order=8'h0;
io_cache_resp_valid=1'h0;
io_csr_hgatp_changed=1'h0;
io_csr_mbmc_BMA=58'h0;
io_csr_priv_virt_changed=1'h0;
io_csr_satp_changed=1'h0;
io_csr_vsatp_changed=1'h0;
io_mem_req_mask_0=1'h0;
io_mem_req_mask_1=1'h0;
io_mem_req_mask_2=1'h0;
io_mem_req_mask_3=1'h0;
io_mem_req_mask_4=1'h0;
io_mem_req_mask_5=1'h0;
io_mem_req_mask_6=1'h0;
io_mem_req_mask_7=1'h0;
io_mem_req_ready=1'h0;
io_mem_resp_bits_id=4'h0;
io_mem_resp_bits_value=512'h0;
io_mem_resp_valid=1'h0;
io_pmp_resp_ld=1'h0;
io_pmp_resp_mmio=1'h0;
io_req_bits_bmppn=36'h0;
io_req_bits_hptw_bypassed=1'h0;
io_req_bits_id=3'h0;
io_req_bits_level=2'h0;
io_req_bits_n=1'h0;
io_req_bits_s2xlate=2'h0;
io_req_bits_vpn=38'h0;
io_req_bits_way_info=4'h0;
io_req_valid=1'h0;
io_resp_ready=1'h0;
io_sfence_valid=1'h0;
io_wakeup_ready=1'h0;
reset=1'h0;
#2;
$display("t=5 io_sfence_valid=%0h io_wakeup_ready=%0h io_resp_ready=%0h io_resp_valid=%0h io_resp_bits_id=%0h",io_sfence_valid,io_wakeup_ready,io_resp_ready,io_resp_valid,io_resp_bits_id);
if (io_cache_req_bits_order !== 8'h7) begin $display("DIFF io_cache_req_bits_order expected=0x7 got=%0h",io_cache_req_bits_order); errors++; end
if (io_cache_req_bits_tag !== 36'h0) begin $display("DIFF io_cache_req_bits_tag expected=0x0 got=%0h",io_cache_req_bits_tag); errors++; end
if (io_cache_req_valid !== 1'h0) begin $display("DIFF io_cache_req_valid expected=0x0 got=%0h",io_cache_req_valid); errors++; end
if (io_cache_resp_ready !== 1'h0) begin $display("DIFF io_cache_resp_ready expected=0x0 got=%0h",io_cache_resp_ready); errors++; end
if (io_mem_req_bits_addr !== 48'h0) begin $display("DIFF io_mem_req_bits_addr expected=0x0 got=%0h",io_mem_req_bits_addr); errors++; end
if (io_mem_req_bits_id !== 4'hf) begin $display("DIFF io_mem_req_bits_id expected=0xf got=%0h",io_mem_req_bits_id); errors++; end
if (io_mem_req_valid !== 1'h0) begin $display("DIFF io_mem_req_valid expected=0x0 got=%0h",io_mem_req_valid); errors++; end
if (io_pmp_req_bits_addr !== 48'h0) begin $display("DIFF io_pmp_req_bits_addr expected=0x0 got=%0h",io_pmp_req_bits_addr); errors++; end
if (io_refill_bits_data !== 64'h0) begin $display("DIFF io_refill_bits_data expected=0x0 got=%0h",io_refill_bits_data); errors++; end
if (io_refill_bits_tag !== 36'h5) begin $display("DIFF io_refill_bits_tag expected=0x5 got=%0h",io_refill_bits_tag); errors++; end
if (io_refill_valid !== 1'h0) begin $display("DIFF io_refill_valid expected=0x0 got=%0h",io_refill_valid); errors++; end
if (io_req_ready !== 1'h1) begin $display("DIFF io_req_ready expected=0x1 got=%0h",io_req_ready); errors++; end
if (io_resp_bits_cf !== 1'h1) begin $display("DIFF io_resp_bits_cf expected=0x1 got=%0h",io_resp_bits_cf); errors++; end
if (io_resp_bits_cfs_0 !== 1'h1) begin $display("DIFF io_resp_bits_cfs_0 expected=0x1 got=%0h",io_resp_bits_cfs_0); errors++; end
if (io_resp_bits_cfs_1 !== 1'h1) begin $display("DIFF io_resp_bits_cfs_1 expected=0x1 got=%0h",io_resp_bits_cfs_1); errors++; end
if (io_resp_bits_cfs_2 !== 1'h1) begin $display("DIFF io_resp_bits_cfs_2 expected=0x1 got=%0h",io_resp_bits_cfs_2); errors++; end
if (io_resp_bits_cfs_3 !== 1'h1) begin $display("DIFF io_resp_bits_cfs_3 expected=0x1 got=%0h",io_resp_bits_cfs_3); errors++; end
if (io_resp_bits_cfs_4 !== 1'h1) begin $display("DIFF io_resp_bits_cfs_4 expected=0x1 got=%0h",io_resp_bits_cfs_4); errors++; end
if (io_resp_bits_cfs_5 !== 1'h1) begin $display("DIFF io_resp_bits_cfs_5 expected=0x1 got=%0h",io_resp_bits_cfs_5); errors++; end
if (io_resp_bits_cfs_6 !== 1'h1) begin $display("DIFF io_resp_bits_cfs_6 expected=0x1 got=%0h",io_resp_bits_cfs_6); errors++; end
if (io_resp_bits_cfs_7 !== 1'h1) begin $display("DIFF io_resp_bits_cfs_7 expected=0x1 got=%0h",io_resp_bits_cfs_7); errors++; end
if (io_resp_bits_id !== 3'h3) begin $display("DIFF io_resp_bits_id expected=0x3 got=%0h",io_resp_bits_id); errors++; end
if (io_resp_valid !== 1'h0) begin $display("DIFF io_resp_valid expected=0x0 got=%0h",io_resp_valid); errors++; end
if (io_wakeup_bits_check_success !== 1'h0) begin $display("DIFF io_wakeup_bits_check_success expected=0x0 got=%0h",io_wakeup_bits_check_success); errors++; end
if (io_wakeup_bits_pte_index !== 3'h3) begin $display("DIFF io_wakeup_bits_pte_index expected=0x3 got=%0h",io_wakeup_bits_pte_index); errors++; end
if (io_wakeup_bits_s2xlate !== 2'h2) begin $display("DIFF io_wakeup_bits_s2xlate expected=0x2 got=%0h",io_wakeup_bits_s2xlate); errors++; end
if (io_wakeup_bits_setIndex !== 6'h15) begin $display("DIFF io_wakeup_bits_setIndex expected=0x15 got=%0h",io_wakeup_bits_setIndex); errors++; end
if (io_wakeup_bits_tag !== 38'h12ab) begin $display("DIFF io_wakeup_bits_tag expected=0x12ab got=%0h",io_wakeup_bits_tag); errors++; end
if (io_wakeup_bits_way_info !== 4'h9) begin $display("DIFF io_wakeup_bits_way_info expected=0x9 got=%0h",io_wakeup_bits_way_info); errors++; end
if (io_wakeup_valid !== 1'h1) begin $display("DIFF io_wakeup_valid expected=0x1 got=%0h",io_wakeup_valid); errors++; end
clock=1; #2; clock=0; #2;
end
if ($test$plusargs("case1")) begin
$display("CASE p1_goal_keep_bits");
io_cache_req_ready=1'h0;
io_cache_resp_bits_cfs_0=1'h0;
io_cache_resp_bits_cfs_1=1'h0;
io_cache_resp_bits_cfs_2=1'h0;
io_cache_resp_bits_cfs_3=1'h0;
io_cache_resp_bits_cfs_4=1'h0;
io_cache_resp_bits_cfs_5=1'h0;
io_cache_resp_bits_cfs_6=1'h0;
io_cache_resp_bits_cfs_7=1'h0;
io_cache_resp_bits_hit=1'h0;
io_cache_resp_bits_order=8'h0;
io_cache_resp_valid=1'h0;
io_csr_hgatp_changed=1'h0;
io_csr_mbmc_BMA=58'h0;
io_csr_priv_virt_changed=1'h0;
io_csr_satp_changed=1'h0;
io_csr_vsatp_changed=1'h0;
io_mem_req_mask_0=1'h0;
io_mem_req_mask_1=1'h0;
io_mem_req_mask_2=1'h0;
io_mem_req_mask_3=1'h0;
io_mem_req_mask_4=1'h0;
io_mem_req_mask_5=1'h0;
io_mem_req_mask_6=1'h0;
io_mem_req_mask_7=1'h0;
io_mem_req_ready=1'h0;
io_mem_resp_bits_id=4'h0;
io_mem_resp_bits_value=512'h0;
io_mem_resp_valid=1'h0;
io_pmp_resp_ld=1'h0;
io_pmp_resp_mmio=1'h0;
io_req_bits_bmppn=36'h0;
io_req_bits_hptw_bypassed=1'h0;
io_req_bits_id=3'h0;
io_req_bits_level=2'h0;
io_req_bits_n=1'h0;
io_req_bits_s2xlate=2'h0;
io_req_bits_vpn=38'h0;
io_req_bits_way_info=4'h0;
io_req_valid=1'h0;
io_resp_ready=1'h0;
io_sfence_valid=1'h0;
io_wakeup_ready=1'h0;
reset=1'h1;
#2;
$display("t=0 io_sfence_valid=%0h io_wakeup_ready=%0h io_resp_ready=%0h io_resp_valid=%0h io_resp_bits_id=%0h",io_sfence_valid,io_wakeup_ready,io_resp_ready,io_resp_valid,io_resp_bits_id);
if (io_cache_req_bits_order !== 8'h7) begin $display("DIFF io_cache_req_bits_order expected=0x7 got=%0h",io_cache_req_bits_order); errors++; end
if (io_cache_req_bits_tag !== 36'h0) begin $display("DIFF io_cache_req_bits_tag expected=0x0 got=%0h",io_cache_req_bits_tag); errors++; end
if (io_cache_req_valid !== 1'h0) begin $display("DIFF io_cache_req_valid expected=0x0 got=%0h",io_cache_req_valid); errors++; end
if (io_cache_resp_ready !== 1'h0) begin $display("DIFF io_cache_resp_ready expected=0x0 got=%0h",io_cache_resp_ready); errors++; end
if (io_mem_req_bits_addr !== 48'h0) begin $display("DIFF io_mem_req_bits_addr expected=0x0 got=%0h",io_mem_req_bits_addr); errors++; end
if (io_mem_req_bits_id !== 4'hf) begin $display("DIFF io_mem_req_bits_id expected=0xf got=%0h",io_mem_req_bits_id); errors++; end
if (io_mem_req_valid !== 1'h0) begin $display("DIFF io_mem_req_valid expected=0x0 got=%0h",io_mem_req_valid); errors++; end
if (io_pmp_req_bits_addr !== 48'h0) begin $display("DIFF io_pmp_req_bits_addr expected=0x0 got=%0h",io_pmp_req_bits_addr); errors++; end
if (io_refill_bits_data !== 64'h0) begin $display("DIFF io_refill_bits_data expected=0x0 got=%0h",io_refill_bits_data); errors++; end
if (io_refill_bits_tag !== 36'h0) begin $display("DIFF io_refill_bits_tag expected=0x0 got=%0h",io_refill_bits_tag); errors++; end
if (io_refill_valid !== 1'h0) begin $display("DIFF io_refill_valid expected=0x0 got=%0h",io_refill_valid); errors++; end
if (io_req_ready !== 1'h1) begin $display("DIFF io_req_ready expected=0x1 got=%0h",io_req_ready); errors++; end
if (io_resp_bits_cf !== 1'h0) begin $display("DIFF io_resp_bits_cf expected=0x0 got=%0h",io_resp_bits_cf); errors++; end
if (io_resp_bits_cfs_0 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_0 expected=0x0 got=%0h",io_resp_bits_cfs_0); errors++; end
if (io_resp_bits_cfs_1 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_1 expected=0x0 got=%0h",io_resp_bits_cfs_1); errors++; end
if (io_resp_bits_cfs_2 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_2 expected=0x0 got=%0h",io_resp_bits_cfs_2); errors++; end
if (io_resp_bits_cfs_3 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_3 expected=0x0 got=%0h",io_resp_bits_cfs_3); errors++; end
if (io_resp_bits_cfs_4 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_4 expected=0x0 got=%0h",io_resp_bits_cfs_4); errors++; end
if (io_resp_bits_cfs_5 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_5 expected=0x0 got=%0h",io_resp_bits_cfs_5); errors++; end
if (io_resp_bits_cfs_6 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_6 expected=0x0 got=%0h",io_resp_bits_cfs_6); errors++; end
if (io_resp_bits_cfs_7 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_7 expected=0x0 got=%0h",io_resp_bits_cfs_7); errors++; end
if (io_resp_bits_id !== 3'h0) begin $display("DIFF io_resp_bits_id expected=0x0 got=%0h",io_resp_bits_id); errors++; end
if (io_resp_valid !== 1'h0) begin $display("DIFF io_resp_valid expected=0x0 got=%0h",io_resp_valid); errors++; end
if (io_wakeup_bits_check_success !== 1'h0) begin $display("DIFF io_wakeup_bits_check_success expected=0x0 got=%0h",io_wakeup_bits_check_success); errors++; end
if (io_wakeup_bits_pte_index !== 3'h0) begin $display("DIFF io_wakeup_bits_pte_index expected=0x0 got=%0h",io_wakeup_bits_pte_index); errors++; end
if (io_wakeup_bits_s2xlate !== 2'h0) begin $display("DIFF io_wakeup_bits_s2xlate expected=0x0 got=%0h",io_wakeup_bits_s2xlate); errors++; end
if (io_wakeup_bits_setIndex !== 6'h0) begin $display("DIFF io_wakeup_bits_setIndex expected=0x0 got=%0h",io_wakeup_bits_setIndex); errors++; end
if (io_wakeup_bits_tag !== 38'h0) begin $display("DIFF io_wakeup_bits_tag expected=0x0 got=%0h",io_wakeup_bits_tag); errors++; end
if (io_wakeup_bits_way_info !== 4'h0) begin $display("DIFF io_wakeup_bits_way_info expected=0x0 got=%0h",io_wakeup_bits_way_info); errors++; end
if (io_wakeup_valid !== 1'h0) begin $display("DIFF io_wakeup_valid expected=0x0 got=%0h",io_wakeup_valid); errors++; end
clock=1; #2; clock=0; #2;
io_cache_req_ready=1'h0;
io_cache_resp_bits_cfs_0=1'h0;
io_cache_resp_bits_cfs_1=1'h0;
io_cache_resp_bits_cfs_2=1'h0;
io_cache_resp_bits_cfs_3=1'h0;
io_cache_resp_bits_cfs_4=1'h0;
io_cache_resp_bits_cfs_5=1'h0;
io_cache_resp_bits_cfs_6=1'h0;
io_cache_resp_bits_cfs_7=1'h0;
io_cache_resp_bits_hit=1'h0;
io_cache_resp_bits_order=8'h0;
io_cache_resp_valid=1'h0;
io_csr_hgatp_changed=1'h0;
io_csr_mbmc_BMA=58'h0;
io_csr_priv_virt_changed=1'h0;
io_csr_satp_changed=1'h0;
io_csr_vsatp_changed=1'h0;
io_mem_req_mask_0=1'h0;
io_mem_req_mask_1=1'h0;
io_mem_req_mask_2=1'h0;
io_mem_req_mask_3=1'h0;
io_mem_req_mask_4=1'h0;
io_mem_req_mask_5=1'h0;
io_mem_req_mask_6=1'h0;
io_mem_req_mask_7=1'h0;
io_mem_req_ready=1'h0;
io_mem_resp_bits_id=4'h0;
io_mem_resp_bits_value=512'h0;
io_mem_resp_valid=1'h0;
io_pmp_resp_ld=1'h0;
io_pmp_resp_mmio=1'h0;
io_req_bits_bmppn=36'h0;
io_req_bits_hptw_bypassed=1'h0;
io_req_bits_id=3'h0;
io_req_bits_level=2'h0;
io_req_bits_n=1'h0;
io_req_bits_s2xlate=2'h0;
io_req_bits_vpn=38'h0;
io_req_bits_way_info=4'h0;
io_req_valid=1'h0;
io_resp_ready=1'h0;
io_sfence_valid=1'h0;
io_wakeup_ready=1'h0;
reset=1'h0;
#2;
$display("t=1 io_sfence_valid=%0h io_wakeup_ready=%0h io_resp_ready=%0h io_resp_valid=%0h io_resp_bits_id=%0h",io_sfence_valid,io_wakeup_ready,io_resp_ready,io_resp_valid,io_resp_bits_id);
if (io_cache_req_bits_order !== 8'h7) begin $display("DIFF io_cache_req_bits_order expected=0x7 got=%0h",io_cache_req_bits_order); errors++; end
if (io_cache_req_bits_tag !== 36'h0) begin $display("DIFF io_cache_req_bits_tag expected=0x0 got=%0h",io_cache_req_bits_tag); errors++; end
if (io_cache_req_valid !== 1'h0) begin $display("DIFF io_cache_req_valid expected=0x0 got=%0h",io_cache_req_valid); errors++; end
if (io_cache_resp_ready !== 1'h0) begin $display("DIFF io_cache_resp_ready expected=0x0 got=%0h",io_cache_resp_ready); errors++; end
if (io_mem_req_bits_addr !== 48'h0) begin $display("DIFF io_mem_req_bits_addr expected=0x0 got=%0h",io_mem_req_bits_addr); errors++; end
if (io_mem_req_bits_id !== 4'hf) begin $display("DIFF io_mem_req_bits_id expected=0xf got=%0h",io_mem_req_bits_id); errors++; end
if (io_mem_req_valid !== 1'h0) begin $display("DIFF io_mem_req_valid expected=0x0 got=%0h",io_mem_req_valid); errors++; end
if (io_pmp_req_bits_addr !== 48'h0) begin $display("DIFF io_pmp_req_bits_addr expected=0x0 got=%0h",io_pmp_req_bits_addr); errors++; end
if (io_refill_bits_data !== 64'h0) begin $display("DIFF io_refill_bits_data expected=0x0 got=%0h",io_refill_bits_data); errors++; end
if (io_refill_bits_tag !== 36'h0) begin $display("DIFF io_refill_bits_tag expected=0x0 got=%0h",io_refill_bits_tag); errors++; end
if (io_refill_valid !== 1'h0) begin $display("DIFF io_refill_valid expected=0x0 got=%0h",io_refill_valid); errors++; end
if (io_req_ready !== 1'h1) begin $display("DIFF io_req_ready expected=0x1 got=%0h",io_req_ready); errors++; end
if (io_resp_bits_cf !== 1'h0) begin $display("DIFF io_resp_bits_cf expected=0x0 got=%0h",io_resp_bits_cf); errors++; end
if (io_resp_bits_cfs_0 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_0 expected=0x0 got=%0h",io_resp_bits_cfs_0); errors++; end
if (io_resp_bits_cfs_1 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_1 expected=0x0 got=%0h",io_resp_bits_cfs_1); errors++; end
if (io_resp_bits_cfs_2 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_2 expected=0x0 got=%0h",io_resp_bits_cfs_2); errors++; end
if (io_resp_bits_cfs_3 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_3 expected=0x0 got=%0h",io_resp_bits_cfs_3); errors++; end
if (io_resp_bits_cfs_4 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_4 expected=0x0 got=%0h",io_resp_bits_cfs_4); errors++; end
if (io_resp_bits_cfs_5 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_5 expected=0x0 got=%0h",io_resp_bits_cfs_5); errors++; end
if (io_resp_bits_cfs_6 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_6 expected=0x0 got=%0h",io_resp_bits_cfs_6); errors++; end
if (io_resp_bits_cfs_7 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_7 expected=0x0 got=%0h",io_resp_bits_cfs_7); errors++; end
if (io_resp_bits_id !== 3'h0) begin $display("DIFF io_resp_bits_id expected=0x0 got=%0h",io_resp_bits_id); errors++; end
if (io_resp_valid !== 1'h0) begin $display("DIFF io_resp_valid expected=0x0 got=%0h",io_resp_valid); errors++; end
if (io_wakeup_bits_check_success !== 1'h0) begin $display("DIFF io_wakeup_bits_check_success expected=0x0 got=%0h",io_wakeup_bits_check_success); errors++; end
if (io_wakeup_bits_pte_index !== 3'h0) begin $display("DIFF io_wakeup_bits_pte_index expected=0x0 got=%0h",io_wakeup_bits_pte_index); errors++; end
if (io_wakeup_bits_s2xlate !== 2'h0) begin $display("DIFF io_wakeup_bits_s2xlate expected=0x0 got=%0h",io_wakeup_bits_s2xlate); errors++; end
if (io_wakeup_bits_setIndex !== 6'h0) begin $display("DIFF io_wakeup_bits_setIndex expected=0x0 got=%0h",io_wakeup_bits_setIndex); errors++; end
if (io_wakeup_bits_tag !== 38'h0) begin $display("DIFF io_wakeup_bits_tag expected=0x0 got=%0h",io_wakeup_bits_tag); errors++; end
if (io_wakeup_bits_way_info !== 4'h0) begin $display("DIFF io_wakeup_bits_way_info expected=0x0 got=%0h",io_wakeup_bits_way_info); errors++; end
if (io_wakeup_valid !== 1'h0) begin $display("DIFF io_wakeup_valid expected=0x0 got=%0h",io_wakeup_valid); errors++; end
clock=1; #2; clock=0; #2;
io_cache_req_ready=1'h0;
io_cache_resp_bits_cfs_0=1'h0;
io_cache_resp_bits_cfs_1=1'h0;
io_cache_resp_bits_cfs_2=1'h0;
io_cache_resp_bits_cfs_3=1'h0;
io_cache_resp_bits_cfs_4=1'h0;
io_cache_resp_bits_cfs_5=1'h0;
io_cache_resp_bits_cfs_6=1'h0;
io_cache_resp_bits_cfs_7=1'h0;
io_cache_resp_bits_hit=1'h0;
io_cache_resp_bits_order=8'h0;
io_cache_resp_valid=1'h0;
io_csr_hgatp_changed=1'h0;
io_csr_mbmc_BMA=58'h0;
io_csr_priv_virt_changed=1'h0;
io_csr_satp_changed=1'h0;
io_csr_vsatp_changed=1'h0;
io_mem_req_mask_0=1'h0;
io_mem_req_mask_1=1'h0;
io_mem_req_mask_2=1'h0;
io_mem_req_mask_3=1'h0;
io_mem_req_mask_4=1'h0;
io_mem_req_mask_5=1'h0;
io_mem_req_mask_6=1'h0;
io_mem_req_mask_7=1'h0;
io_mem_req_ready=1'h0;
io_mem_resp_bits_id=4'h0;
io_mem_resp_bits_value=512'h0;
io_mem_resp_valid=1'h0;
io_pmp_resp_ld=1'h0;
io_pmp_resp_mmio=1'h0;
io_req_bits_bmppn=36'h5;
io_req_bits_hptw_bypassed=1'h1;
io_req_bits_id=3'h3;
io_req_bits_level=2'h0;
io_req_bits_n=1'h0;
io_req_bits_s2xlate=2'h2;
io_req_bits_vpn=38'h12ab;
io_req_bits_way_info=4'h9;
io_req_valid=1'h1;
io_resp_ready=1'h0;
io_sfence_valid=1'h0;
io_wakeup_ready=1'h0;
reset=1'h0;
#2;
$display("t=2 io_sfence_valid=%0h io_wakeup_ready=%0h io_resp_ready=%0h io_resp_valid=%0h io_resp_bits_id=%0h",io_sfence_valid,io_wakeup_ready,io_resp_ready,io_resp_valid,io_resp_bits_id);
if (io_cache_req_bits_order !== 8'h7) begin $display("DIFF io_cache_req_bits_order expected=0x7 got=%0h",io_cache_req_bits_order); errors++; end
if (io_cache_req_bits_tag !== 36'h0) begin $display("DIFF io_cache_req_bits_tag expected=0x0 got=%0h",io_cache_req_bits_tag); errors++; end
if (io_cache_req_valid !== 1'h0) begin $display("DIFF io_cache_req_valid expected=0x0 got=%0h",io_cache_req_valid); errors++; end
if (io_cache_resp_ready !== 1'h0) begin $display("DIFF io_cache_resp_ready expected=0x0 got=%0h",io_cache_resp_ready); errors++; end
if (io_mem_req_bits_addr !== 48'h0) begin $display("DIFF io_mem_req_bits_addr expected=0x0 got=%0h",io_mem_req_bits_addr); errors++; end
if (io_mem_req_bits_id !== 4'hf) begin $display("DIFF io_mem_req_bits_id expected=0xf got=%0h",io_mem_req_bits_id); errors++; end
if (io_mem_req_valid !== 1'h0) begin $display("DIFF io_mem_req_valid expected=0x0 got=%0h",io_mem_req_valid); errors++; end
if (io_pmp_req_bits_addr !== 48'h0) begin $display("DIFF io_pmp_req_bits_addr expected=0x0 got=%0h",io_pmp_req_bits_addr); errors++; end
if (io_refill_bits_data !== 64'h0) begin $display("DIFF io_refill_bits_data expected=0x0 got=%0h",io_refill_bits_data); errors++; end
if (io_refill_bits_tag !== 36'h0) begin $display("DIFF io_refill_bits_tag expected=0x0 got=%0h",io_refill_bits_tag); errors++; end
if (io_refill_valid !== 1'h0) begin $display("DIFF io_refill_valid expected=0x0 got=%0h",io_refill_valid); errors++; end
if (io_req_ready !== 1'h1) begin $display("DIFF io_req_ready expected=0x1 got=%0h",io_req_ready); errors++; end
if (io_resp_bits_cf !== 1'h0) begin $display("DIFF io_resp_bits_cf expected=0x0 got=%0h",io_resp_bits_cf); errors++; end
if (io_resp_bits_cfs_0 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_0 expected=0x0 got=%0h",io_resp_bits_cfs_0); errors++; end
if (io_resp_bits_cfs_1 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_1 expected=0x0 got=%0h",io_resp_bits_cfs_1); errors++; end
if (io_resp_bits_cfs_2 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_2 expected=0x0 got=%0h",io_resp_bits_cfs_2); errors++; end
if (io_resp_bits_cfs_3 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_3 expected=0x0 got=%0h",io_resp_bits_cfs_3); errors++; end
if (io_resp_bits_cfs_4 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_4 expected=0x0 got=%0h",io_resp_bits_cfs_4); errors++; end
if (io_resp_bits_cfs_5 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_5 expected=0x0 got=%0h",io_resp_bits_cfs_5); errors++; end
if (io_resp_bits_cfs_6 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_6 expected=0x0 got=%0h",io_resp_bits_cfs_6); errors++; end
if (io_resp_bits_cfs_7 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_7 expected=0x0 got=%0h",io_resp_bits_cfs_7); errors++; end
if (io_resp_bits_id !== 3'h0) begin $display("DIFF io_resp_bits_id expected=0x0 got=%0h",io_resp_bits_id); errors++; end
if (io_resp_valid !== 1'h0) begin $display("DIFF io_resp_valid expected=0x0 got=%0h",io_resp_valid); errors++; end
if (io_wakeup_bits_check_success !== 1'h0) begin $display("DIFF io_wakeup_bits_check_success expected=0x0 got=%0h",io_wakeup_bits_check_success); errors++; end
if (io_wakeup_bits_pte_index !== 3'h0) begin $display("DIFF io_wakeup_bits_pte_index expected=0x0 got=%0h",io_wakeup_bits_pte_index); errors++; end
if (io_wakeup_bits_s2xlate !== 2'h0) begin $display("DIFF io_wakeup_bits_s2xlate expected=0x0 got=%0h",io_wakeup_bits_s2xlate); errors++; end
if (io_wakeup_bits_setIndex !== 6'h0) begin $display("DIFF io_wakeup_bits_setIndex expected=0x0 got=%0h",io_wakeup_bits_setIndex); errors++; end
if (io_wakeup_bits_tag !== 38'h0) begin $display("DIFF io_wakeup_bits_tag expected=0x0 got=%0h",io_wakeup_bits_tag); errors++; end
if (io_wakeup_bits_way_info !== 4'h0) begin $display("DIFF io_wakeup_bits_way_info expected=0x0 got=%0h",io_wakeup_bits_way_info); errors++; end
if (io_wakeup_valid !== 1'h0) begin $display("DIFF io_wakeup_valid expected=0x0 got=%0h",io_wakeup_valid); errors++; end
clock=1; #2; clock=0; #2;
io_cache_req_ready=1'h0;
io_cache_resp_bits_cfs_0=1'h0;
io_cache_resp_bits_cfs_1=1'h0;
io_cache_resp_bits_cfs_2=1'h0;
io_cache_resp_bits_cfs_3=1'h0;
io_cache_resp_bits_cfs_4=1'h0;
io_cache_resp_bits_cfs_5=1'h0;
io_cache_resp_bits_cfs_6=1'h0;
io_cache_resp_bits_cfs_7=1'h0;
io_cache_resp_bits_hit=1'h0;
io_cache_resp_bits_order=8'h0;
io_cache_resp_valid=1'h0;
io_csr_hgatp_changed=1'h0;
io_csr_mbmc_BMA=58'h0;
io_csr_priv_virt_changed=1'h0;
io_csr_satp_changed=1'h0;
io_csr_vsatp_changed=1'h0;
io_mem_req_mask_0=1'h0;
io_mem_req_mask_1=1'h0;
io_mem_req_mask_2=1'h0;
io_mem_req_mask_3=1'h0;
io_mem_req_mask_4=1'h0;
io_mem_req_mask_5=1'h0;
io_mem_req_mask_6=1'h0;
io_mem_req_mask_7=1'h0;
io_mem_req_ready=1'h0;
io_mem_resp_bits_id=4'h0;
io_mem_resp_bits_value=512'h0;
io_mem_resp_valid=1'h0;
io_pmp_resp_ld=1'h0;
io_pmp_resp_mmio=1'h0;
io_req_bits_bmppn=36'h42;
io_req_bits_hptw_bypassed=1'h1;
io_req_bits_id=3'h6;
io_req_bits_level=2'h0;
io_req_bits_n=1'h0;
io_req_bits_s2xlate=2'h2;
io_req_bits_vpn=38'h12ab;
io_req_bits_way_info=4'h9;
io_req_valid=1'h1;
io_resp_ready=1'h0;
io_sfence_valid=1'h0;
io_wakeup_ready=1'h0;
reset=1'h0;
#2;
$display("t=3 io_sfence_valid=%0h io_wakeup_ready=%0h io_resp_ready=%0h io_resp_valid=%0h io_resp_bits_id=%0h",io_sfence_valid,io_wakeup_ready,io_resp_ready,io_resp_valid,io_resp_bits_id);
if (io_cache_req_bits_order !== 8'h7) begin $display("DIFF io_cache_req_bits_order expected=0x7 got=%0h",io_cache_req_bits_order); errors++; end
if (io_cache_req_bits_tag !== 36'h0) begin $display("DIFF io_cache_req_bits_tag expected=0x0 got=%0h",io_cache_req_bits_tag); errors++; end
if (io_cache_req_valid !== 1'h0) begin $display("DIFF io_cache_req_valid expected=0x0 got=%0h",io_cache_req_valid); errors++; end
if (io_cache_resp_ready !== 1'h0) begin $display("DIFF io_cache_resp_ready expected=0x0 got=%0h",io_cache_resp_ready); errors++; end
if (io_mem_req_bits_addr !== 48'h0) begin $display("DIFF io_mem_req_bits_addr expected=0x0 got=%0h",io_mem_req_bits_addr); errors++; end
if (io_mem_req_bits_id !== 4'hf) begin $display("DIFF io_mem_req_bits_id expected=0xf got=%0h",io_mem_req_bits_id); errors++; end
if (io_mem_req_valid !== 1'h0) begin $display("DIFF io_mem_req_valid expected=0x0 got=%0h",io_mem_req_valid); errors++; end
if (io_pmp_req_bits_addr !== 48'h0) begin $display("DIFF io_pmp_req_bits_addr expected=0x0 got=%0h",io_pmp_req_bits_addr); errors++; end
if (io_refill_bits_data !== 64'h0) begin $display("DIFF io_refill_bits_data expected=0x0 got=%0h",io_refill_bits_data); errors++; end
if (io_refill_bits_tag !== 36'h0) begin $display("DIFF io_refill_bits_tag expected=0x0 got=%0h",io_refill_bits_tag); errors++; end
if (io_refill_valid !== 1'h0) begin $display("DIFF io_refill_valid expected=0x0 got=%0h",io_refill_valid); errors++; end
if (io_req_ready !== 1'h1) begin $display("DIFF io_req_ready expected=0x1 got=%0h",io_req_ready); errors++; end
if (io_resp_bits_cf !== 1'h0) begin $display("DIFF io_resp_bits_cf expected=0x0 got=%0h",io_resp_bits_cf); errors++; end
if (io_resp_bits_cfs_0 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_0 expected=0x0 got=%0h",io_resp_bits_cfs_0); errors++; end
if (io_resp_bits_cfs_1 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_1 expected=0x0 got=%0h",io_resp_bits_cfs_1); errors++; end
if (io_resp_bits_cfs_2 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_2 expected=0x0 got=%0h",io_resp_bits_cfs_2); errors++; end
if (io_resp_bits_cfs_3 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_3 expected=0x0 got=%0h",io_resp_bits_cfs_3); errors++; end
if (io_resp_bits_cfs_4 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_4 expected=0x0 got=%0h",io_resp_bits_cfs_4); errors++; end
if (io_resp_bits_cfs_5 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_5 expected=0x0 got=%0h",io_resp_bits_cfs_5); errors++; end
if (io_resp_bits_cfs_6 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_6 expected=0x0 got=%0h",io_resp_bits_cfs_6); errors++; end
if (io_resp_bits_cfs_7 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_7 expected=0x0 got=%0h",io_resp_bits_cfs_7); errors++; end
if (io_resp_bits_id !== 3'h0) begin $display("DIFF io_resp_bits_id expected=0x0 got=%0h",io_resp_bits_id); errors++; end
if (io_resp_valid !== 1'h0) begin $display("DIFF io_resp_valid expected=0x0 got=%0h",io_resp_valid); errors++; end
if (io_wakeup_bits_check_success !== 1'h0) begin $display("DIFF io_wakeup_bits_check_success expected=0x0 got=%0h",io_wakeup_bits_check_success); errors++; end
if (io_wakeup_bits_pte_index !== 3'h0) begin $display("DIFF io_wakeup_bits_pte_index expected=0x0 got=%0h",io_wakeup_bits_pte_index); errors++; end
if (io_wakeup_bits_s2xlate !== 2'h0) begin $display("DIFF io_wakeup_bits_s2xlate expected=0x0 got=%0h",io_wakeup_bits_s2xlate); errors++; end
if (io_wakeup_bits_setIndex !== 6'h0) begin $display("DIFF io_wakeup_bits_setIndex expected=0x0 got=%0h",io_wakeup_bits_setIndex); errors++; end
if (io_wakeup_bits_tag !== 38'h0) begin $display("DIFF io_wakeup_bits_tag expected=0x0 got=%0h",io_wakeup_bits_tag); errors++; end
if (io_wakeup_bits_way_info !== 4'h0) begin $display("DIFF io_wakeup_bits_way_info expected=0x0 got=%0h",io_wakeup_bits_way_info); errors++; end
if (io_wakeup_valid !== 1'h0) begin $display("DIFF io_wakeup_valid expected=0x0 got=%0h",io_wakeup_valid); errors++; end
clock=1; #2; clock=0; #2;
io_cache_req_ready=1'h1;
io_cache_resp_bits_cfs_0=1'h0;
io_cache_resp_bits_cfs_1=1'h0;
io_cache_resp_bits_cfs_2=1'h0;
io_cache_resp_bits_cfs_3=1'h0;
io_cache_resp_bits_cfs_4=1'h0;
io_cache_resp_bits_cfs_5=1'h0;
io_cache_resp_bits_cfs_6=1'h0;
io_cache_resp_bits_cfs_7=1'h0;
io_cache_resp_bits_hit=1'h0;
io_cache_resp_bits_order=8'h0;
io_cache_resp_valid=1'h0;
io_csr_hgatp_changed=1'h0;
io_csr_mbmc_BMA=58'h0;
io_csr_priv_virt_changed=1'h0;
io_csr_satp_changed=1'h0;
io_csr_vsatp_changed=1'h0;
io_mem_req_mask_0=1'h0;
io_mem_req_mask_1=1'h0;
io_mem_req_mask_2=1'h0;
io_mem_req_mask_3=1'h0;
io_mem_req_mask_4=1'h0;
io_mem_req_mask_5=1'h0;
io_mem_req_mask_6=1'h0;
io_mem_req_mask_7=1'h0;
io_mem_req_ready=1'h0;
io_mem_resp_bits_id=4'h0;
io_mem_resp_bits_value=512'h0;
io_mem_resp_valid=1'h0;
io_pmp_resp_ld=1'h0;
io_pmp_resp_mmio=1'h0;
io_req_bits_bmppn=36'h0;
io_req_bits_hptw_bypassed=1'h0;
io_req_bits_id=3'h0;
io_req_bits_level=2'h0;
io_req_bits_n=1'h0;
io_req_bits_s2xlate=2'h0;
io_req_bits_vpn=38'h0;
io_req_bits_way_info=4'h0;
io_req_valid=1'h0;
io_resp_ready=1'h0;
io_sfence_valid=1'h0;
io_wakeup_ready=1'h0;
reset=1'h0;
#2;
$display("t=4 io_sfence_valid=%0h io_wakeup_ready=%0h io_resp_ready=%0h io_resp_valid=%0h io_resp_bits_id=%0h",io_sfence_valid,io_wakeup_ready,io_resp_ready,io_resp_valid,io_resp_bits_id);
if (io_cache_req_bits_order !== 8'h0) begin $display("DIFF io_cache_req_bits_order expected=0x0 got=%0h",io_cache_req_bits_order); errors++; end
if (io_cache_req_bits_tag !== 36'h5) begin $display("DIFF io_cache_req_bits_tag expected=0x5 got=%0h",io_cache_req_bits_tag); errors++; end
if (io_cache_req_valid !== 1'h1) begin $display("DIFF io_cache_req_valid expected=0x1 got=%0h",io_cache_req_valid); errors++; end
if (io_cache_resp_ready !== 1'h0) begin $display("DIFF io_cache_resp_ready expected=0x0 got=%0h",io_cache_resp_ready); errors++; end
if (io_mem_req_bits_addr !== 48'h0) begin $display("DIFF io_mem_req_bits_addr expected=0x0 got=%0h",io_mem_req_bits_addr); errors++; end
if (io_mem_req_bits_id !== 4'hf) begin $display("DIFF io_mem_req_bits_id expected=0xf got=%0h",io_mem_req_bits_id); errors++; end
if (io_mem_req_valid !== 1'h0) begin $display("DIFF io_mem_req_valid expected=0x0 got=%0h",io_mem_req_valid); errors++; end
if (io_pmp_req_bits_addr !== 48'h8) begin $display("DIFF io_pmp_req_bits_addr expected=0x8 got=%0h",io_pmp_req_bits_addr); errors++; end
if (io_refill_bits_data !== 64'h0) begin $display("DIFF io_refill_bits_data expected=0x0 got=%0h",io_refill_bits_data); errors++; end
if (io_refill_bits_tag !== 36'h0) begin $display("DIFF io_refill_bits_tag expected=0x0 got=%0h",io_refill_bits_tag); errors++; end
if (io_refill_valid !== 1'h0) begin $display("DIFF io_refill_valid expected=0x0 got=%0h",io_refill_valid); errors++; end
if (io_req_ready !== 1'h1) begin $display("DIFF io_req_ready expected=0x1 got=%0h",io_req_ready); errors++; end
if (io_resp_bits_cf !== 1'h0) begin $display("DIFF io_resp_bits_cf expected=0x0 got=%0h",io_resp_bits_cf); errors++; end
if (io_resp_bits_cfs_0 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_0 expected=0x0 got=%0h",io_resp_bits_cfs_0); errors++; end
if (io_resp_bits_cfs_1 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_1 expected=0x0 got=%0h",io_resp_bits_cfs_1); errors++; end
if (io_resp_bits_cfs_2 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_2 expected=0x0 got=%0h",io_resp_bits_cfs_2); errors++; end
if (io_resp_bits_cfs_3 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_3 expected=0x0 got=%0h",io_resp_bits_cfs_3); errors++; end
if (io_resp_bits_cfs_4 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_4 expected=0x0 got=%0h",io_resp_bits_cfs_4); errors++; end
if (io_resp_bits_cfs_5 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_5 expected=0x0 got=%0h",io_resp_bits_cfs_5); errors++; end
if (io_resp_bits_cfs_6 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_6 expected=0x0 got=%0h",io_resp_bits_cfs_6); errors++; end
if (io_resp_bits_cfs_7 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_7 expected=0x0 got=%0h",io_resp_bits_cfs_7); errors++; end
if (io_resp_bits_id !== 3'h0) begin $display("DIFF io_resp_bits_id expected=0x0 got=%0h",io_resp_bits_id); errors++; end
if (io_resp_valid !== 1'h0) begin $display("DIFF io_resp_valid expected=0x0 got=%0h",io_resp_valid); errors++; end
if (io_wakeup_bits_check_success !== 1'h0) begin $display("DIFF io_wakeup_bits_check_success expected=0x0 got=%0h",io_wakeup_bits_check_success); errors++; end
if (io_wakeup_bits_pte_index !== 3'h0) begin $display("DIFF io_wakeup_bits_pte_index expected=0x0 got=%0h",io_wakeup_bits_pte_index); errors++; end
if (io_wakeup_bits_s2xlate !== 2'h0) begin $display("DIFF io_wakeup_bits_s2xlate expected=0x0 got=%0h",io_wakeup_bits_s2xlate); errors++; end
if (io_wakeup_bits_setIndex !== 6'h0) begin $display("DIFF io_wakeup_bits_setIndex expected=0x0 got=%0h",io_wakeup_bits_setIndex); errors++; end
if (io_wakeup_bits_tag !== 38'h0) begin $display("DIFF io_wakeup_bits_tag expected=0x0 got=%0h",io_wakeup_bits_tag); errors++; end
if (io_wakeup_bits_way_info !== 4'h0) begin $display("DIFF io_wakeup_bits_way_info expected=0x0 got=%0h",io_wakeup_bits_way_info); errors++; end
if (io_wakeup_valid !== 1'h0) begin $display("DIFF io_wakeup_valid expected=0x0 got=%0h",io_wakeup_valid); errors++; end
clock=1; #2; clock=0; #2;
io_cache_req_ready=1'h1;
io_cache_resp_bits_cfs_0=1'h0;
io_cache_resp_bits_cfs_1=1'h0;
io_cache_resp_bits_cfs_2=1'h0;
io_cache_resp_bits_cfs_3=1'h0;
io_cache_resp_bits_cfs_4=1'h0;
io_cache_resp_bits_cfs_5=1'h0;
io_cache_resp_bits_cfs_6=1'h0;
io_cache_resp_bits_cfs_7=1'h0;
io_cache_resp_bits_hit=1'h0;
io_cache_resp_bits_order=8'h0;
io_cache_resp_valid=1'h0;
io_csr_hgatp_changed=1'h0;
io_csr_mbmc_BMA=58'h0;
io_csr_priv_virt_changed=1'h0;
io_csr_satp_changed=1'h0;
io_csr_vsatp_changed=1'h0;
io_mem_req_mask_0=1'h0;
io_mem_req_mask_1=1'h0;
io_mem_req_mask_2=1'h0;
io_mem_req_mask_3=1'h0;
io_mem_req_mask_4=1'h0;
io_mem_req_mask_5=1'h0;
io_mem_req_mask_6=1'h0;
io_mem_req_mask_7=1'h0;
io_mem_req_ready=1'h0;
io_mem_resp_bits_id=4'h0;
io_mem_resp_bits_value=512'h0;
io_mem_resp_valid=1'h0;
io_pmp_resp_ld=1'h0;
io_pmp_resp_mmio=1'h0;
io_req_bits_bmppn=36'h0;
io_req_bits_hptw_bypassed=1'h0;
io_req_bits_id=3'h0;
io_req_bits_level=2'h0;
io_req_bits_n=1'h0;
io_req_bits_s2xlate=2'h0;
io_req_bits_vpn=38'h0;
io_req_bits_way_info=4'h0;
io_req_valid=1'h0;
io_resp_ready=1'h0;
io_sfence_valid=1'h0;
io_wakeup_ready=1'h0;
reset=1'h0;
#2;
$display("t=5 io_sfence_valid=%0h io_wakeup_ready=%0h io_resp_ready=%0h io_resp_valid=%0h io_resp_bits_id=%0h",io_sfence_valid,io_wakeup_ready,io_resp_ready,io_resp_valid,io_resp_bits_id);
if (io_cache_req_bits_order !== 8'h1) begin $display("DIFF io_cache_req_bits_order expected=0x1 got=%0h",io_cache_req_bits_order); errors++; end
if (io_cache_req_bits_tag !== 36'h42) begin $display("DIFF io_cache_req_bits_tag expected=0x42 got=%0h",io_cache_req_bits_tag); errors++; end
if (io_cache_req_valid !== 1'h1) begin $display("DIFF io_cache_req_valid expected=0x1 got=%0h",io_cache_req_valid); errors++; end
if (io_cache_resp_ready !== 1'h1) begin $display("DIFF io_cache_resp_ready expected=0x1 got=%0h",io_cache_resp_ready); errors++; end
if (io_mem_req_bits_addr !== 48'h0) begin $display("DIFF io_mem_req_bits_addr expected=0x0 got=%0h",io_mem_req_bits_addr); errors++; end
if (io_mem_req_bits_id !== 4'hf) begin $display("DIFF io_mem_req_bits_id expected=0xf got=%0h",io_mem_req_bits_id); errors++; end
if (io_mem_req_valid !== 1'h0) begin $display("DIFF io_mem_req_valid expected=0x0 got=%0h",io_mem_req_valid); errors++; end
if (io_pmp_req_bits_addr !== 48'h8) begin $display("DIFF io_pmp_req_bits_addr expected=0x8 got=%0h",io_pmp_req_bits_addr); errors++; end
if (io_refill_bits_data !== 64'h0) begin $display("DIFF io_refill_bits_data expected=0x0 got=%0h",io_refill_bits_data); errors++; end
if (io_refill_bits_tag !== 36'h0) begin $display("DIFF io_refill_bits_tag expected=0x0 got=%0h",io_refill_bits_tag); errors++; end
if (io_refill_valid !== 1'h0) begin $display("DIFF io_refill_valid expected=0x0 got=%0h",io_refill_valid); errors++; end
if (io_req_ready !== 1'h1) begin $display("DIFF io_req_ready expected=0x1 got=%0h",io_req_ready); errors++; end
if (io_resp_bits_cf !== 1'h0) begin $display("DIFF io_resp_bits_cf expected=0x0 got=%0h",io_resp_bits_cf); errors++; end
if (io_resp_bits_cfs_0 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_0 expected=0x0 got=%0h",io_resp_bits_cfs_0); errors++; end
if (io_resp_bits_cfs_1 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_1 expected=0x0 got=%0h",io_resp_bits_cfs_1); errors++; end
if (io_resp_bits_cfs_2 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_2 expected=0x0 got=%0h",io_resp_bits_cfs_2); errors++; end
if (io_resp_bits_cfs_3 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_3 expected=0x0 got=%0h",io_resp_bits_cfs_3); errors++; end
if (io_resp_bits_cfs_4 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_4 expected=0x0 got=%0h",io_resp_bits_cfs_4); errors++; end
if (io_resp_bits_cfs_5 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_5 expected=0x0 got=%0h",io_resp_bits_cfs_5); errors++; end
if (io_resp_bits_cfs_6 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_6 expected=0x0 got=%0h",io_resp_bits_cfs_6); errors++; end
if (io_resp_bits_cfs_7 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_7 expected=0x0 got=%0h",io_resp_bits_cfs_7); errors++; end
if (io_resp_bits_id !== 3'h0) begin $display("DIFF io_resp_bits_id expected=0x0 got=%0h",io_resp_bits_id); errors++; end
if (io_resp_valid !== 1'h0) begin $display("DIFF io_resp_valid expected=0x0 got=%0h",io_resp_valid); errors++; end
if (io_wakeup_bits_check_success !== 1'h0) begin $display("DIFF io_wakeup_bits_check_success expected=0x0 got=%0h",io_wakeup_bits_check_success); errors++; end
if (io_wakeup_bits_pte_index !== 3'h0) begin $display("DIFF io_wakeup_bits_pte_index expected=0x0 got=%0h",io_wakeup_bits_pte_index); errors++; end
if (io_wakeup_bits_s2xlate !== 2'h0) begin $display("DIFF io_wakeup_bits_s2xlate expected=0x0 got=%0h",io_wakeup_bits_s2xlate); errors++; end
if (io_wakeup_bits_setIndex !== 6'h0) begin $display("DIFF io_wakeup_bits_setIndex expected=0x0 got=%0h",io_wakeup_bits_setIndex); errors++; end
if (io_wakeup_bits_tag !== 38'h0) begin $display("DIFF io_wakeup_bits_tag expected=0x0 got=%0h",io_wakeup_bits_tag); errors++; end
if (io_wakeup_bits_way_info !== 4'h0) begin $display("DIFF io_wakeup_bits_way_info expected=0x0 got=%0h",io_wakeup_bits_way_info); errors++; end
if (io_wakeup_valid !== 1'h0) begin $display("DIFF io_wakeup_valid expected=0x0 got=%0h",io_wakeup_valid); errors++; end
clock=1; #2; clock=0; #2;
io_cache_req_ready=1'h0;
io_cache_resp_bits_cfs_0=1'h0;
io_cache_resp_bits_cfs_1=1'h0;
io_cache_resp_bits_cfs_2=1'h0;
io_cache_resp_bits_cfs_3=1'h0;
io_cache_resp_bits_cfs_4=1'h0;
io_cache_resp_bits_cfs_5=1'h1;
io_cache_resp_bits_cfs_6=1'h0;
io_cache_resp_bits_cfs_7=1'h0;
io_cache_resp_bits_hit=1'h1;
io_cache_resp_bits_order=8'h1;
io_cache_resp_valid=1'h1;
io_csr_hgatp_changed=1'h0;
io_csr_mbmc_BMA=58'h0;
io_csr_priv_virt_changed=1'h0;
io_csr_satp_changed=1'h0;
io_csr_vsatp_changed=1'h0;
io_mem_req_mask_0=1'h0;
io_mem_req_mask_1=1'h0;
io_mem_req_mask_2=1'h0;
io_mem_req_mask_3=1'h0;
io_mem_req_mask_4=1'h0;
io_mem_req_mask_5=1'h0;
io_mem_req_mask_6=1'h0;
io_mem_req_mask_7=1'h0;
io_mem_req_ready=1'h0;
io_mem_resp_bits_id=4'h0;
io_mem_resp_bits_value=512'h0;
io_mem_resp_valid=1'h0;
io_pmp_resp_ld=1'h0;
io_pmp_resp_mmio=1'h0;
io_req_bits_bmppn=36'h0;
io_req_bits_hptw_bypassed=1'h0;
io_req_bits_id=3'h0;
io_req_bits_level=2'h0;
io_req_bits_n=1'h0;
io_req_bits_s2xlate=2'h0;
io_req_bits_vpn=38'h0;
io_req_bits_way_info=4'h0;
io_req_valid=1'h0;
io_resp_ready=1'h0;
io_sfence_valid=1'h0;
io_wakeup_ready=1'h0;
reset=1'h0;
#2;
$display("t=6 io_sfence_valid=%0h io_wakeup_ready=%0h io_resp_ready=%0h io_resp_valid=%0h io_resp_bits_id=%0h",io_sfence_valid,io_wakeup_ready,io_resp_ready,io_resp_valid,io_resp_bits_id);
if (io_cache_req_bits_order !== 8'h7) begin $display("DIFF io_cache_req_bits_order expected=0x7 got=%0h",io_cache_req_bits_order); errors++; end
if (io_cache_req_bits_tag !== 36'h0) begin $display("DIFF io_cache_req_bits_tag expected=0x0 got=%0h",io_cache_req_bits_tag); errors++; end
if (io_cache_req_valid !== 1'h0) begin $display("DIFF io_cache_req_valid expected=0x0 got=%0h",io_cache_req_valid); errors++; end
if (io_cache_resp_ready !== 1'h1) begin $display("DIFF io_cache_resp_ready expected=0x1 got=%0h",io_cache_resp_ready); errors++; end
if (io_mem_req_bits_addr !== 48'h0) begin $display("DIFF io_mem_req_bits_addr expected=0x0 got=%0h",io_mem_req_bits_addr); errors++; end
if (io_mem_req_bits_id !== 4'hf) begin $display("DIFF io_mem_req_bits_id expected=0xf got=%0h",io_mem_req_bits_id); errors++; end
if (io_mem_req_valid !== 1'h0) begin $display("DIFF io_mem_req_valid expected=0x0 got=%0h",io_mem_req_valid); errors++; end
if (io_pmp_req_bits_addr !== 48'h8) begin $display("DIFF io_pmp_req_bits_addr expected=0x8 got=%0h",io_pmp_req_bits_addr); errors++; end
if (io_refill_bits_data !== 64'h0) begin $display("DIFF io_refill_bits_data expected=0x0 got=%0h",io_refill_bits_data); errors++; end
if (io_refill_bits_tag !== 36'h0) begin $display("DIFF io_refill_bits_tag expected=0x0 got=%0h",io_refill_bits_tag); errors++; end
if (io_refill_valid !== 1'h0) begin $display("DIFF io_refill_valid expected=0x0 got=%0h",io_refill_valid); errors++; end
if (io_req_ready !== 1'h1) begin $display("DIFF io_req_ready expected=0x1 got=%0h",io_req_ready); errors++; end
if (io_resp_bits_cf !== 1'h0) begin $display("DIFF io_resp_bits_cf expected=0x0 got=%0h",io_resp_bits_cf); errors++; end
if (io_resp_bits_cfs_0 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_0 expected=0x0 got=%0h",io_resp_bits_cfs_0); errors++; end
if (io_resp_bits_cfs_1 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_1 expected=0x0 got=%0h",io_resp_bits_cfs_1); errors++; end
if (io_resp_bits_cfs_2 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_2 expected=0x0 got=%0h",io_resp_bits_cfs_2); errors++; end
if (io_resp_bits_cfs_3 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_3 expected=0x0 got=%0h",io_resp_bits_cfs_3); errors++; end
if (io_resp_bits_cfs_4 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_4 expected=0x0 got=%0h",io_resp_bits_cfs_4); errors++; end
if (io_resp_bits_cfs_5 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_5 expected=0x0 got=%0h",io_resp_bits_cfs_5); errors++; end
if (io_resp_bits_cfs_6 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_6 expected=0x0 got=%0h",io_resp_bits_cfs_6); errors++; end
if (io_resp_bits_cfs_7 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_7 expected=0x0 got=%0h",io_resp_bits_cfs_7); errors++; end
if (io_resp_bits_id !== 3'h0) begin $display("DIFF io_resp_bits_id expected=0x0 got=%0h",io_resp_bits_id); errors++; end
if (io_resp_valid !== 1'h0) begin $display("DIFF io_resp_valid expected=0x0 got=%0h",io_resp_valid); errors++; end
if (io_wakeup_bits_check_success !== 1'h0) begin $display("DIFF io_wakeup_bits_check_success expected=0x0 got=%0h",io_wakeup_bits_check_success); errors++; end
if (io_wakeup_bits_pte_index !== 3'h0) begin $display("DIFF io_wakeup_bits_pte_index expected=0x0 got=%0h",io_wakeup_bits_pte_index); errors++; end
if (io_wakeup_bits_s2xlate !== 2'h0) begin $display("DIFF io_wakeup_bits_s2xlate expected=0x0 got=%0h",io_wakeup_bits_s2xlate); errors++; end
if (io_wakeup_bits_setIndex !== 6'h0) begin $display("DIFF io_wakeup_bits_setIndex expected=0x0 got=%0h",io_wakeup_bits_setIndex); errors++; end
if (io_wakeup_bits_tag !== 38'h0) begin $display("DIFF io_wakeup_bits_tag expected=0x0 got=%0h",io_wakeup_bits_tag); errors++; end
if (io_wakeup_bits_way_info !== 4'h0) begin $display("DIFF io_wakeup_bits_way_info expected=0x0 got=%0h",io_wakeup_bits_way_info); errors++; end
if (io_wakeup_valid !== 1'h0) begin $display("DIFF io_wakeup_valid expected=0x0 got=%0h",io_wakeup_valid); errors++; end
clock=1; #2; clock=0; #2;
io_cache_req_ready=1'h0;
io_cache_resp_bits_cfs_0=1'h0;
io_cache_resp_bits_cfs_1=1'h0;
io_cache_resp_bits_cfs_2=1'h0;
io_cache_resp_bits_cfs_3=1'h0;
io_cache_resp_bits_cfs_4=1'h0;
io_cache_resp_bits_cfs_5=1'h1;
io_cache_resp_bits_cfs_6=1'h0;
io_cache_resp_bits_cfs_7=1'h0;
io_cache_resp_bits_hit=1'h1;
io_cache_resp_bits_order=8'h0;
io_cache_resp_valid=1'h1;
io_csr_hgatp_changed=1'h0;
io_csr_mbmc_BMA=58'h0;
io_csr_priv_virt_changed=1'h0;
io_csr_satp_changed=1'h0;
io_csr_vsatp_changed=1'h0;
io_mem_req_mask_0=1'h0;
io_mem_req_mask_1=1'h0;
io_mem_req_mask_2=1'h0;
io_mem_req_mask_3=1'h0;
io_mem_req_mask_4=1'h0;
io_mem_req_mask_5=1'h0;
io_mem_req_mask_6=1'h0;
io_mem_req_mask_7=1'h0;
io_mem_req_ready=1'h0;
io_mem_resp_bits_id=4'h0;
io_mem_resp_bits_value=512'h0;
io_mem_resp_valid=1'h0;
io_pmp_resp_ld=1'h0;
io_pmp_resp_mmio=1'h0;
io_req_bits_bmppn=36'h0;
io_req_bits_hptw_bypassed=1'h0;
io_req_bits_id=3'h0;
io_req_bits_level=2'h0;
io_req_bits_n=1'h0;
io_req_bits_s2xlate=2'h0;
io_req_bits_vpn=38'h0;
io_req_bits_way_info=4'h0;
io_req_valid=1'h0;
io_resp_ready=1'h0;
io_sfence_valid=1'h0;
io_wakeup_ready=1'h0;
reset=1'h0;
#2;
$display("t=7 io_sfence_valid=%0h io_wakeup_ready=%0h io_resp_ready=%0h io_resp_valid=%0h io_resp_bits_id=%0h",io_sfence_valid,io_wakeup_ready,io_resp_ready,io_resp_valid,io_resp_bits_id);
if (io_cache_req_bits_order !== 8'h7) begin $display("DIFF io_cache_req_bits_order expected=0x7 got=%0h",io_cache_req_bits_order); errors++; end
if (io_cache_req_bits_tag !== 36'h0) begin $display("DIFF io_cache_req_bits_tag expected=0x0 got=%0h",io_cache_req_bits_tag); errors++; end
if (io_cache_req_valid !== 1'h0) begin $display("DIFF io_cache_req_valid expected=0x0 got=%0h",io_cache_req_valid); errors++; end
if (io_cache_resp_ready !== 1'h1) begin $display("DIFF io_cache_resp_ready expected=0x1 got=%0h",io_cache_resp_ready); errors++; end
if (io_mem_req_bits_addr !== 48'h0) begin $display("DIFF io_mem_req_bits_addr expected=0x0 got=%0h",io_mem_req_bits_addr); errors++; end
if (io_mem_req_bits_id !== 4'hf) begin $display("DIFF io_mem_req_bits_id expected=0xf got=%0h",io_mem_req_bits_id); errors++; end
if (io_mem_req_valid !== 1'h0) begin $display("DIFF io_mem_req_valid expected=0x0 got=%0h",io_mem_req_valid); errors++; end
if (io_pmp_req_bits_addr !== 48'h8) begin $display("DIFF io_pmp_req_bits_addr expected=0x8 got=%0h",io_pmp_req_bits_addr); errors++; end
if (io_refill_bits_data !== 64'h0) begin $display("DIFF io_refill_bits_data expected=0x0 got=%0h",io_refill_bits_data); errors++; end
if (io_refill_bits_tag !== 36'h42) begin $display("DIFF io_refill_bits_tag expected=0x42 got=%0h",io_refill_bits_tag); errors++; end
if (io_refill_valid !== 1'h0) begin $display("DIFF io_refill_valid expected=0x0 got=%0h",io_refill_valid); errors++; end
if (io_req_ready !== 1'h1) begin $display("DIFF io_req_ready expected=0x1 got=%0h",io_req_ready); errors++; end
if (io_resp_bits_cf !== 1'h0) begin $display("DIFF io_resp_bits_cf expected=0x0 got=%0h",io_resp_bits_cf); errors++; end
if (io_resp_bits_cfs_0 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_0 expected=0x0 got=%0h",io_resp_bits_cfs_0); errors++; end
if (io_resp_bits_cfs_1 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_1 expected=0x0 got=%0h",io_resp_bits_cfs_1); errors++; end
if (io_resp_bits_cfs_2 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_2 expected=0x0 got=%0h",io_resp_bits_cfs_2); errors++; end
if (io_resp_bits_cfs_3 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_3 expected=0x0 got=%0h",io_resp_bits_cfs_3); errors++; end
if (io_resp_bits_cfs_4 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_4 expected=0x0 got=%0h",io_resp_bits_cfs_4); errors++; end
if (io_resp_bits_cfs_5 !== 1'h1) begin $display("DIFF io_resp_bits_cfs_5 expected=0x1 got=%0h",io_resp_bits_cfs_5); errors++; end
if (io_resp_bits_cfs_6 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_6 expected=0x0 got=%0h",io_resp_bits_cfs_6); errors++; end
if (io_resp_bits_cfs_7 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_7 expected=0x0 got=%0h",io_resp_bits_cfs_7); errors++; end
if (io_resp_bits_id !== 3'h6) begin $display("DIFF io_resp_bits_id expected=0x6 got=%0h",io_resp_bits_id); errors++; end
if (io_resp_valid !== 1'h1) begin $display("DIFF io_resp_valid expected=0x1 got=%0h",io_resp_valid); errors++; end
if (io_wakeup_bits_check_success !== 1'h0) begin $display("DIFF io_wakeup_bits_check_success expected=0x0 got=%0h",io_wakeup_bits_check_success); errors++; end
if (io_wakeup_bits_pte_index !== 3'h0) begin $display("DIFF io_wakeup_bits_pte_index expected=0x0 got=%0h",io_wakeup_bits_pte_index); errors++; end
if (io_wakeup_bits_s2xlate !== 2'h0) begin $display("DIFF io_wakeup_bits_s2xlate expected=0x0 got=%0h",io_wakeup_bits_s2xlate); errors++; end
if (io_wakeup_bits_setIndex !== 6'h0) begin $display("DIFF io_wakeup_bits_setIndex expected=0x0 got=%0h",io_wakeup_bits_setIndex); errors++; end
if (io_wakeup_bits_tag !== 38'h0) begin $display("DIFF io_wakeup_bits_tag expected=0x0 got=%0h",io_wakeup_bits_tag); errors++; end
if (io_wakeup_bits_way_info !== 4'h0) begin $display("DIFF io_wakeup_bits_way_info expected=0x0 got=%0h",io_wakeup_bits_way_info); errors++; end
if (io_wakeup_valid !== 1'h0) begin $display("DIFF io_wakeup_valid expected=0x0 got=%0h",io_wakeup_valid); errors++; end
clock=1; #2; clock=0; #2;
io_cache_req_ready=1'h0;
io_cache_resp_bits_cfs_0=1'h0;
io_cache_resp_bits_cfs_1=1'h0;
io_cache_resp_bits_cfs_2=1'h0;
io_cache_resp_bits_cfs_3=1'h0;
io_cache_resp_bits_cfs_4=1'h0;
io_cache_resp_bits_cfs_5=1'h0;
io_cache_resp_bits_cfs_6=1'h0;
io_cache_resp_bits_cfs_7=1'h0;
io_cache_resp_bits_hit=1'h0;
io_cache_resp_bits_order=8'h0;
io_cache_resp_valid=1'h0;
io_csr_hgatp_changed=1'h0;
io_csr_mbmc_BMA=58'h0;
io_csr_priv_virt_changed=1'h0;
io_csr_satp_changed=1'h0;
io_csr_vsatp_changed=1'h0;
io_mem_req_mask_0=1'h0;
io_mem_req_mask_1=1'h0;
io_mem_req_mask_2=1'h0;
io_mem_req_mask_3=1'h0;
io_mem_req_mask_4=1'h0;
io_mem_req_mask_5=1'h0;
io_mem_req_mask_6=1'h0;
io_mem_req_mask_7=1'h0;
io_mem_req_ready=1'h0;
io_mem_resp_bits_id=4'h0;
io_mem_resp_bits_value=512'h0;
io_mem_resp_valid=1'h0;
io_pmp_resp_ld=1'h0;
io_pmp_resp_mmio=1'h0;
io_req_bits_bmppn=36'h0;
io_req_bits_hptw_bypassed=1'h0;
io_req_bits_id=3'h0;
io_req_bits_level=2'h0;
io_req_bits_n=1'h0;
io_req_bits_s2xlate=2'h0;
io_req_bits_vpn=38'h0;
io_req_bits_way_info=4'h0;
io_req_valid=1'h0;
io_resp_ready=1'h0;
io_sfence_valid=1'h0;
io_wakeup_ready=1'h0;
reset=1'h0;
#2;
$display("t=8 io_sfence_valid=%0h io_wakeup_ready=%0h io_resp_ready=%0h io_resp_valid=%0h io_resp_bits_id=%0h",io_sfence_valid,io_wakeup_ready,io_resp_ready,io_resp_valid,io_resp_bits_id);
if (io_cache_req_bits_order !== 8'h7) begin $display("DIFF io_cache_req_bits_order expected=0x7 got=%0h",io_cache_req_bits_order); errors++; end
if (io_cache_req_bits_tag !== 36'h0) begin $display("DIFF io_cache_req_bits_tag expected=0x0 got=%0h",io_cache_req_bits_tag); errors++; end
if (io_cache_req_valid !== 1'h0) begin $display("DIFF io_cache_req_valid expected=0x0 got=%0h",io_cache_req_valid); errors++; end
if (io_cache_resp_ready !== 1'h0) begin $display("DIFF io_cache_resp_ready expected=0x0 got=%0h",io_cache_resp_ready); errors++; end
if (io_mem_req_bits_addr !== 48'h0) begin $display("DIFF io_mem_req_bits_addr expected=0x0 got=%0h",io_mem_req_bits_addr); errors++; end
if (io_mem_req_bits_id !== 4'hf) begin $display("DIFF io_mem_req_bits_id expected=0xf got=%0h",io_mem_req_bits_id); errors++; end
if (io_mem_req_valid !== 1'h0) begin $display("DIFF io_mem_req_valid expected=0x0 got=%0h",io_mem_req_valid); errors++; end
if (io_pmp_req_bits_addr !== 48'h8) begin $display("DIFF io_pmp_req_bits_addr expected=0x8 got=%0h",io_pmp_req_bits_addr); errors++; end
if (io_refill_bits_data !== 64'h0) begin $display("DIFF io_refill_bits_data expected=0x0 got=%0h",io_refill_bits_data); errors++; end
if (io_refill_bits_tag !== 36'h5) begin $display("DIFF io_refill_bits_tag expected=0x5 got=%0h",io_refill_bits_tag); errors++; end
if (io_refill_valid !== 1'h0) begin $display("DIFF io_refill_valid expected=0x0 got=%0h",io_refill_valid); errors++; end
if (io_req_ready !== 1'h1) begin $display("DIFF io_req_ready expected=0x1 got=%0h",io_req_ready); errors++; end
if (io_resp_bits_cf !== 1'h1) begin $display("DIFF io_resp_bits_cf expected=0x1 got=%0h",io_resp_bits_cf); errors++; end
if (io_resp_bits_cfs_0 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_0 expected=0x0 got=%0h",io_resp_bits_cfs_0); errors++; end
if (io_resp_bits_cfs_1 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_1 expected=0x0 got=%0h",io_resp_bits_cfs_1); errors++; end
if (io_resp_bits_cfs_2 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_2 expected=0x0 got=%0h",io_resp_bits_cfs_2); errors++; end
if (io_resp_bits_cfs_3 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_3 expected=0x0 got=%0h",io_resp_bits_cfs_3); errors++; end
if (io_resp_bits_cfs_4 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_4 expected=0x0 got=%0h",io_resp_bits_cfs_4); errors++; end
if (io_resp_bits_cfs_5 !== 1'h1) begin $display("DIFF io_resp_bits_cfs_5 expected=0x1 got=%0h",io_resp_bits_cfs_5); errors++; end
if (io_resp_bits_cfs_6 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_6 expected=0x0 got=%0h",io_resp_bits_cfs_6); errors++; end
if (io_resp_bits_cfs_7 !== 1'h0) begin $display("DIFF io_resp_bits_cfs_7 expected=0x0 got=%0h",io_resp_bits_cfs_7); errors++; end
if (io_resp_bits_id !== 3'h3) begin $display("DIFF io_resp_bits_id expected=0x3 got=%0h",io_resp_bits_id); errors++; end
if (io_resp_valid !== 1'h1) begin $display("DIFF io_resp_valid expected=0x1 got=%0h",io_resp_valid); errors++; end
if (io_wakeup_bits_check_success !== 1'h0) begin $display("DIFF io_wakeup_bits_check_success expected=0x0 got=%0h",io_wakeup_bits_check_success); errors++; end
if (io_wakeup_bits_pte_index !== 3'h0) begin $display("DIFF io_wakeup_bits_pte_index expected=0x0 got=%0h",io_wakeup_bits_pte_index); errors++; end
if (io_wakeup_bits_s2xlate !== 2'h0) begin $display("DIFF io_wakeup_bits_s2xlate expected=0x0 got=%0h",io_wakeup_bits_s2xlate); errors++; end
if (io_wakeup_bits_setIndex !== 6'h0) begin $display("DIFF io_wakeup_bits_setIndex expected=0x0 got=%0h",io_wakeup_bits_setIndex); errors++; end
if (io_wakeup_bits_tag !== 38'h0) begin $display("DIFF io_wakeup_bits_tag expected=0x0 got=%0h",io_wakeup_bits_tag); errors++; end
if (io_wakeup_bits_way_info !== 4'h0) begin $display("DIFF io_wakeup_bits_way_info expected=0x0 got=%0h",io_wakeup_bits_way_info); errors++; end
if (io_wakeup_valid !== 1'h0) begin $display("DIFF io_wakeup_valid expected=0x0 got=%0h",io_wakeup_valid); errors++; end
clock=1; #2; clock=0; #2;
end
if (errors) $fatal(1,"Port mismatch");
$display("all port differences=%0d",errors); $finish; end endmodule
