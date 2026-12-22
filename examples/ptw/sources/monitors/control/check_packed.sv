module Packed(
input [867:0] stage_other,
input  clock,
input  reset,
input  io_sfence_valid,
input [3:0] io_csr_satp_mode,
input [15:0] io_csr_satp_asid,
input [43:0] io_csr_satp_ppn,
input  io_csr_satp_changed,
input [3:0] io_csr_vsatp_mode,
input [15:0] io_csr_vsatp_asid,
input [43:0] io_csr_vsatp_ppn,
input  io_csr_vsatp_changed,
input [3:0] io_csr_hgatp_mode,
input [15:0] io_csr_hgatp_vmid,
input  io_csr_hgatp_changed,
input  io_csr_mbmc_BME,
input  io_csr_mbmc_CMODE,
input  io_csr_priv_virt_changed,
input  io_csr_mPBMTE,
input  io_csr_hPBMTE,
input  io_req_valid,
input [37:0] io_req_bits_req_info_vpn,
input [1:0] io_req_bits_req_info_s2xlate,
input [1:0] io_req_bits_req_info_source,
input  io_req_bits_l3Hit,
input  io_req_bits_l2Hit,
input [43:0] io_req_bits_ppn,
input  io_req_bits_stage1Hit,
input [34:0] io_req_bits_stage1_entry_0_tag,
input [15:0] io_req_bits_stage1_entry_0_asid,
input [13:0] io_req_bits_stage1_entry_0_vmid,
input  io_req_bits_stage1_entry_0_n,
input [1:0] io_req_bits_stage1_entry_0_pbmt,
input  io_req_bits_stage1_entry_0_perm_d,
input  io_req_bits_stage1_entry_0_perm_a,
input  io_req_bits_stage1_entry_0_perm_g,
input  io_req_bits_stage1_entry_0_perm_u,
input  io_req_bits_stage1_entry_0_perm_x,
input  io_req_bits_stage1_entry_0_perm_w,
input  io_req_bits_stage1_entry_0_perm_r,
input [1:0] io_req_bits_stage1_entry_0_level,
input  io_req_bits_stage1_entry_0_v,
input [40:0] io_req_bits_stage1_entry_0_ppn,
input [2:0] io_req_bits_stage1_entry_0_ppn_low,
input  io_req_bits_stage1_entry_0_pf,
input  io_req_bits_stage1_entry_0_cf,
input  io_req_bits_stage1_pteidx_0,
input  io_req_bits_stage1_pteidx_1,
input  io_req_bits_stage1_pteidx_2,
input  io_req_bits_stage1_pteidx_3,
input  io_req_bits_stage1_pteidx_4,
input  io_req_bits_stage1_pteidx_5,
input  io_req_bits_stage1_pteidx_6,
input  io_req_bits_stage1_pteidx_7,
input  io_req_bits_stage1_not_super,
input  io_req_bits_bitmapCheck_jmp_bitmap_check,
input [63:0] io_req_bits_bitmapCheck_pte,
input [1:0] io_req_bits_bitmapCheck_SPlevel,
input  io_resp_ready,
input  io_llptw_ready,
input  io_hptw_req_ready,
input  io_hptw_resp_valid,
input [37:0] io_hptw_resp_bits_h_resp_entry_tag,
input [13:0] io_hptw_resp_bits_h_resp_entry_vmid,
input  io_hptw_resp_bits_h_resp_entry_n,
input [1:0] io_hptw_resp_bits_h_resp_entry_pbmt,
input [37:0] io_hptw_resp_bits_h_resp_entry_ppn,
input  io_hptw_resp_bits_h_resp_entry_perm_d,
input  io_hptw_resp_bits_h_resp_entry_perm_a,
input  io_hptw_resp_bits_h_resp_entry_perm_x,
input  io_hptw_resp_bits_h_resp_entry_perm_w,
input  io_hptw_resp_bits_h_resp_entry_perm_r,
input [1:0] io_hptw_resp_bits_h_resp_entry_level,
input  io_hptw_resp_bits_h_resp_gpf,
input  io_hptw_resp_bits_h_resp_gaf,
input  io_mem_req_ready,
input  io_mem_resp_valid,
input [63:0] io_mem_resp_bits,
input  io_mem_mask,
input  io_pmp_resp_ld,
input  io_pmp_resp_mmio,
input  io_bitmap_req_ready,
input  io_bitmap_resp_valid,
input  io_bitmap_resp_bits_cf,
output io_req_ready,
output io_resp_valid,
output io_mem_req_valid,
output io_llptw_valid,
output io_hptw_req_valid,
output io_bitmap_req_valid,
output io_bitmap_resp_ready,
output io_resp_bits_resp_entry_0_af,
output io_resp_bits_resp_entry_0_cf,
output io_resp_bits_h_resp_gpf
);


wire [1:0] io_resp_bits_source;
wire [1:0] io_resp_bits_s2xlate;
wire [34:0] io_resp_bits_resp_entry_0_tag;
wire [15:0] io_resp_bits_resp_entry_0_asid;
wire [13:0] io_resp_bits_resp_entry_0_vmid;
wire  io_resp_bits_resp_entry_0_n;
wire [1:0] io_resp_bits_resp_entry_0_pbmt;
wire  io_resp_bits_resp_entry_0_perm_d;
wire  io_resp_bits_resp_entry_0_perm_a;
wire  io_resp_bits_resp_entry_0_perm_g;
wire  io_resp_bits_resp_entry_0_perm_u;
wire  io_resp_bits_resp_entry_0_perm_x;
wire  io_resp_bits_resp_entry_0_perm_w;
wire  io_resp_bits_resp_entry_0_perm_r;
wire [1:0] io_resp_bits_resp_entry_0_level;
wire  io_resp_bits_resp_entry_0_v;
wire [40:0] io_resp_bits_resp_entry_0_ppn;
wire [2:0] io_resp_bits_resp_entry_0_ppn_low;

wire  io_resp_bits_resp_entry_0_pf;

wire [34:0] io_resp_bits_resp_entry_1_tag;
wire [15:0] io_resp_bits_resp_entry_1_asid;
wire [13:0] io_resp_bits_resp_entry_1_vmid;
wire  io_resp_bits_resp_entry_1_n;
wire [1:0] io_resp_bits_resp_entry_1_pbmt;
wire  io_resp_bits_resp_entry_1_perm_d;
wire  io_resp_bits_resp_entry_1_perm_a;
wire  io_resp_bits_resp_entry_1_perm_g;
wire  io_resp_bits_resp_entry_1_perm_u;
wire  io_resp_bits_resp_entry_1_perm_x;
wire  io_resp_bits_resp_entry_1_perm_w;
wire  io_resp_bits_resp_entry_1_perm_r;
wire [1:0] io_resp_bits_resp_entry_1_level;
wire  io_resp_bits_resp_entry_1_v;
wire [40:0] io_resp_bits_resp_entry_1_ppn;
wire [2:0] io_resp_bits_resp_entry_1_ppn_low;
wire  io_resp_bits_resp_entry_1_af;
wire  io_resp_bits_resp_entry_1_pf;
wire  io_resp_bits_resp_entry_1_cf;
wire [34:0] io_resp_bits_resp_entry_2_tag;
wire [15:0] io_resp_bits_resp_entry_2_asid;
wire [13:0] io_resp_bits_resp_entry_2_vmid;
wire  io_resp_bits_resp_entry_2_n;
wire [1:0] io_resp_bits_resp_entry_2_pbmt;
wire  io_resp_bits_resp_entry_2_perm_d;
wire  io_resp_bits_resp_entry_2_perm_a;
wire  io_resp_bits_resp_entry_2_perm_g;
wire  io_resp_bits_resp_entry_2_perm_u;
wire  io_resp_bits_resp_entry_2_perm_x;
wire  io_resp_bits_resp_entry_2_perm_w;
wire  io_resp_bits_resp_entry_2_perm_r;
wire [1:0] io_resp_bits_resp_entry_2_level;
wire  io_resp_bits_resp_entry_2_v;
wire [40:0] io_resp_bits_resp_entry_2_ppn;
wire [2:0] io_resp_bits_resp_entry_2_ppn_low;
wire  io_resp_bits_resp_entry_2_af;
wire  io_resp_bits_resp_entry_2_pf;
wire  io_resp_bits_resp_entry_2_cf;
wire [34:0] io_resp_bits_resp_entry_3_tag;
wire [15:0] io_resp_bits_resp_entry_3_asid;
wire [13:0] io_resp_bits_resp_entry_3_vmid;
wire  io_resp_bits_resp_entry_3_n;
wire [1:0] io_resp_bits_resp_entry_3_pbmt;
wire  io_resp_bits_resp_entry_3_perm_d;
wire  io_resp_bits_resp_entry_3_perm_a;
wire  io_resp_bits_resp_entry_3_perm_g;
wire  io_resp_bits_resp_entry_3_perm_u;
wire  io_resp_bits_resp_entry_3_perm_x;
wire  io_resp_bits_resp_entry_3_perm_w;
wire  io_resp_bits_resp_entry_3_perm_r;
wire [1:0] io_resp_bits_resp_entry_3_level;
wire  io_resp_bits_resp_entry_3_v;
wire [40:0] io_resp_bits_resp_entry_3_ppn;
wire [2:0] io_resp_bits_resp_entry_3_ppn_low;
wire  io_resp_bits_resp_entry_3_af;
wire  io_resp_bits_resp_entry_3_pf;
wire  io_resp_bits_resp_entry_3_cf;
wire [34:0] io_resp_bits_resp_entry_4_tag;
wire [15:0] io_resp_bits_resp_entry_4_asid;
wire [13:0] io_resp_bits_resp_entry_4_vmid;
wire  io_resp_bits_resp_entry_4_n;
wire [1:0] io_resp_bits_resp_entry_4_pbmt;
wire  io_resp_bits_resp_entry_4_perm_d;
wire  io_resp_bits_resp_entry_4_perm_a;
wire  io_resp_bits_resp_entry_4_perm_g;
wire  io_resp_bits_resp_entry_4_perm_u;
wire  io_resp_bits_resp_entry_4_perm_x;
wire  io_resp_bits_resp_entry_4_perm_w;
wire  io_resp_bits_resp_entry_4_perm_r;
wire [1:0] io_resp_bits_resp_entry_4_level;
wire  io_resp_bits_resp_entry_4_v;
wire [40:0] io_resp_bits_resp_entry_4_ppn;
wire [2:0] io_resp_bits_resp_entry_4_ppn_low;
wire  io_resp_bits_resp_entry_4_af;
wire  io_resp_bits_resp_entry_4_pf;
wire  io_resp_bits_resp_entry_4_cf;
wire [34:0] io_resp_bits_resp_entry_5_tag;
wire [15:0] io_resp_bits_resp_entry_5_asid;
wire [13:0] io_resp_bits_resp_entry_5_vmid;
wire  io_resp_bits_resp_entry_5_n;
wire [1:0] io_resp_bits_resp_entry_5_pbmt;
wire  io_resp_bits_resp_entry_5_perm_d;
wire  io_resp_bits_resp_entry_5_perm_a;
wire  io_resp_bits_resp_entry_5_perm_g;
wire  io_resp_bits_resp_entry_5_perm_u;
wire  io_resp_bits_resp_entry_5_perm_x;
wire  io_resp_bits_resp_entry_5_perm_w;
wire  io_resp_bits_resp_entry_5_perm_r;
wire [1:0] io_resp_bits_resp_entry_5_level;
wire  io_resp_bits_resp_entry_5_v;
wire [40:0] io_resp_bits_resp_entry_5_ppn;
wire [2:0] io_resp_bits_resp_entry_5_ppn_low;
wire  io_resp_bits_resp_entry_5_af;
wire  io_resp_bits_resp_entry_5_pf;
wire  io_resp_bits_resp_entry_5_cf;
wire [34:0] io_resp_bits_resp_entry_6_tag;
wire [15:0] io_resp_bits_resp_entry_6_asid;
wire [13:0] io_resp_bits_resp_entry_6_vmid;
wire  io_resp_bits_resp_entry_6_n;
wire [1:0] io_resp_bits_resp_entry_6_pbmt;
wire  io_resp_bits_resp_entry_6_perm_d;
wire  io_resp_bits_resp_entry_6_perm_a;
wire  io_resp_bits_resp_entry_6_perm_g;
wire  io_resp_bits_resp_entry_6_perm_u;
wire  io_resp_bits_resp_entry_6_perm_x;
wire  io_resp_bits_resp_entry_6_perm_w;
wire  io_resp_bits_resp_entry_6_perm_r;
wire [1:0] io_resp_bits_resp_entry_6_level;
wire  io_resp_bits_resp_entry_6_v;
wire [40:0] io_resp_bits_resp_entry_6_ppn;
wire [2:0] io_resp_bits_resp_entry_6_ppn_low;
wire  io_resp_bits_resp_entry_6_af;
wire  io_resp_bits_resp_entry_6_pf;
wire  io_resp_bits_resp_entry_6_cf;
wire [34:0] io_resp_bits_resp_entry_7_tag;
wire [15:0] io_resp_bits_resp_entry_7_asid;
wire [13:0] io_resp_bits_resp_entry_7_vmid;
wire  io_resp_bits_resp_entry_7_n;
wire [1:0] io_resp_bits_resp_entry_7_pbmt;
wire  io_resp_bits_resp_entry_7_perm_d;
wire  io_resp_bits_resp_entry_7_perm_a;
wire  io_resp_bits_resp_entry_7_perm_g;
wire  io_resp_bits_resp_entry_7_perm_u;
wire  io_resp_bits_resp_entry_7_perm_x;
wire  io_resp_bits_resp_entry_7_perm_w;
wire  io_resp_bits_resp_entry_7_perm_r;
wire [1:0] io_resp_bits_resp_entry_7_level;
wire  io_resp_bits_resp_entry_7_v;
wire [40:0] io_resp_bits_resp_entry_7_ppn;
wire [2:0] io_resp_bits_resp_entry_7_ppn_low;
wire  io_resp_bits_resp_entry_7_af;
wire  io_resp_bits_resp_entry_7_pf;
wire  io_resp_bits_resp_entry_7_cf;
wire  io_resp_bits_resp_pteidx_0;
wire  io_resp_bits_resp_pteidx_1;
wire  io_resp_bits_resp_pteidx_2;
wire  io_resp_bits_resp_pteidx_3;
wire  io_resp_bits_resp_pteidx_4;
wire  io_resp_bits_resp_pteidx_5;
wire  io_resp_bits_resp_pteidx_6;
wire  io_resp_bits_resp_pteidx_7;
wire  io_resp_bits_resp_not_super;
wire [37:0] io_resp_bits_h_resp_entry_tag;
wire [13:0] io_resp_bits_h_resp_entry_vmid;
wire  io_resp_bits_h_resp_entry_n;
wire [1:0] io_resp_bits_h_resp_entry_pbmt;
wire [37:0] io_resp_bits_h_resp_entry_ppn;
wire  io_resp_bits_h_resp_entry_perm_d;
wire  io_resp_bits_h_resp_entry_perm_a;
wire  io_resp_bits_h_resp_entry_perm_x;
wire  io_resp_bits_h_resp_entry_perm_w;
wire  io_resp_bits_h_resp_entry_perm_r;
wire [1:0] io_resp_bits_h_resp_entry_level;

wire  io_resp_bits_h_resp_gaf;

wire [37:0] io_llptw_bits_req_info_vpn;
wire [1:0] io_llptw_bits_req_info_s2xlate;
wire [1:0] io_llptw_bits_req_info_source;

wire [1:0] io_hptw_req_bits_source;
wire [43:0] io_hptw_req_bits_gvpn;

wire [47:0] io_mem_req_bits_addr;
wire [47:0] io_pmp_req_bits_addr;
wire [37:0] io_refill_req_info_vpn;
wire [1:0] io_refill_req_info_s2xlate;
wire [1:0] io_refill_req_info_source;
wire [1:0] io_refill_level;

wire [35:0] io_bitmap_req_bits_bmppn;
wire [37:0] io_bitmap_req_bits_vpn;
wire [1:0] io_bitmap_req_bits_level;
wire [1:0] io_bitmap_req_bits_s2xlate;
wire  io_bitmap_req_bits_n;

wire [5:0] io_perf_0_value;
wire [5:0] io_perf_1_value;
wire [5:0] io_perf_2_value;
wire [5:0] io_perf_3_value;
wire [5:0] io_perf_4_value;
wire [5:0] io_perf_5_value;
wire [5:0] io_perf_6_value;
wire [34:0] io_req_bits_stage1_entry_1_tag;
wire [15:0] io_req_bits_stage1_entry_1_asid;
wire [13:0] io_req_bits_stage1_entry_1_vmid;
wire  io_req_bits_stage1_entry_1_n;
wire [1:0] io_req_bits_stage1_entry_1_pbmt;
wire  io_req_bits_stage1_entry_1_perm_d;
wire  io_req_bits_stage1_entry_1_perm_a;
wire  io_req_bits_stage1_entry_1_perm_g;
wire  io_req_bits_stage1_entry_1_perm_u;
wire  io_req_bits_stage1_entry_1_perm_x;
wire  io_req_bits_stage1_entry_1_perm_w;
wire  io_req_bits_stage1_entry_1_perm_r;
wire [1:0] io_req_bits_stage1_entry_1_level;
wire  io_req_bits_stage1_entry_1_v;
wire [40:0] io_req_bits_stage1_entry_1_ppn;
wire [2:0] io_req_bits_stage1_entry_1_ppn_low;
wire  io_req_bits_stage1_entry_1_pf;
wire  io_req_bits_stage1_entry_1_cf;
wire [34:0] io_req_bits_stage1_entry_2_tag;
wire [15:0] io_req_bits_stage1_entry_2_asid;
wire [13:0] io_req_bits_stage1_entry_2_vmid;
wire  io_req_bits_stage1_entry_2_n;
wire [1:0] io_req_bits_stage1_entry_2_pbmt;
wire  io_req_bits_stage1_entry_2_perm_d;
wire  io_req_bits_stage1_entry_2_perm_a;
wire  io_req_bits_stage1_entry_2_perm_g;
wire  io_req_bits_stage1_entry_2_perm_u;
wire  io_req_bits_stage1_entry_2_perm_x;
wire  io_req_bits_stage1_entry_2_perm_w;
wire  io_req_bits_stage1_entry_2_perm_r;
wire [1:0] io_req_bits_stage1_entry_2_level;
wire  io_req_bits_stage1_entry_2_v;
wire [40:0] io_req_bits_stage1_entry_2_ppn;
wire [2:0] io_req_bits_stage1_entry_2_ppn_low;
wire  io_req_bits_stage1_entry_2_pf;
wire  io_req_bits_stage1_entry_2_cf;
wire [34:0] io_req_bits_stage1_entry_3_tag;
wire [15:0] io_req_bits_stage1_entry_3_asid;
wire [13:0] io_req_bits_stage1_entry_3_vmid;
wire  io_req_bits_stage1_entry_3_n;
wire [1:0] io_req_bits_stage1_entry_3_pbmt;
wire  io_req_bits_stage1_entry_3_perm_d;
wire  io_req_bits_stage1_entry_3_perm_a;
wire  io_req_bits_stage1_entry_3_perm_g;
wire  io_req_bits_stage1_entry_3_perm_u;
wire  io_req_bits_stage1_entry_3_perm_x;
wire  io_req_bits_stage1_entry_3_perm_w;
wire  io_req_bits_stage1_entry_3_perm_r;
wire [1:0] io_req_bits_stage1_entry_3_level;
wire  io_req_bits_stage1_entry_3_v;
wire [40:0] io_req_bits_stage1_entry_3_ppn;
wire [2:0] io_req_bits_stage1_entry_3_ppn_low;
wire  io_req_bits_stage1_entry_3_pf;
wire  io_req_bits_stage1_entry_3_cf;
wire [34:0] io_req_bits_stage1_entry_4_tag;
wire [15:0] io_req_bits_stage1_entry_4_asid;
wire [13:0] io_req_bits_stage1_entry_4_vmid;
wire  io_req_bits_stage1_entry_4_n;
wire [1:0] io_req_bits_stage1_entry_4_pbmt;
wire  io_req_bits_stage1_entry_4_perm_d;
wire  io_req_bits_stage1_entry_4_perm_a;
wire  io_req_bits_stage1_entry_4_perm_g;
wire  io_req_bits_stage1_entry_4_perm_u;
wire  io_req_bits_stage1_entry_4_perm_x;
wire  io_req_bits_stage1_entry_4_perm_w;
wire  io_req_bits_stage1_entry_4_perm_r;
wire [1:0] io_req_bits_stage1_entry_4_level;
wire  io_req_bits_stage1_entry_4_v;
wire [40:0] io_req_bits_stage1_entry_4_ppn;
wire [2:0] io_req_bits_stage1_entry_4_ppn_low;
wire  io_req_bits_stage1_entry_4_pf;
wire  io_req_bits_stage1_entry_4_cf;
wire [34:0] io_req_bits_stage1_entry_5_tag;
wire [15:0] io_req_bits_stage1_entry_5_asid;
wire [13:0] io_req_bits_stage1_entry_5_vmid;
wire  io_req_bits_stage1_entry_5_n;
wire [1:0] io_req_bits_stage1_entry_5_pbmt;
wire  io_req_bits_stage1_entry_5_perm_d;
wire  io_req_bits_stage1_entry_5_perm_a;
wire  io_req_bits_stage1_entry_5_perm_g;
wire  io_req_bits_stage1_entry_5_perm_u;
wire  io_req_bits_stage1_entry_5_perm_x;
wire  io_req_bits_stage1_entry_5_perm_w;
wire  io_req_bits_stage1_entry_5_perm_r;
wire [1:0] io_req_bits_stage1_entry_5_level;
wire  io_req_bits_stage1_entry_5_v;
wire [40:0] io_req_bits_stage1_entry_5_ppn;
wire [2:0] io_req_bits_stage1_entry_5_ppn_low;
wire  io_req_bits_stage1_entry_5_pf;
wire  io_req_bits_stage1_entry_5_cf;
wire [34:0] io_req_bits_stage1_entry_6_tag;
wire [15:0] io_req_bits_stage1_entry_6_asid;
wire [13:0] io_req_bits_stage1_entry_6_vmid;
wire  io_req_bits_stage1_entry_6_n;
wire [1:0] io_req_bits_stage1_entry_6_pbmt;
wire  io_req_bits_stage1_entry_6_perm_d;
wire  io_req_bits_stage1_entry_6_perm_a;
wire  io_req_bits_stage1_entry_6_perm_g;
wire  io_req_bits_stage1_entry_6_perm_u;
wire  io_req_bits_stage1_entry_6_perm_x;
wire  io_req_bits_stage1_entry_6_perm_w;
wire  io_req_bits_stage1_entry_6_perm_r;
wire [1:0] io_req_bits_stage1_entry_6_level;
wire  io_req_bits_stage1_entry_6_v;
wire [40:0] io_req_bits_stage1_entry_6_ppn;
wire [2:0] io_req_bits_stage1_entry_6_ppn_low;
wire  io_req_bits_stage1_entry_6_pf;
wire  io_req_bits_stage1_entry_6_cf;
wire [34:0] io_req_bits_stage1_entry_7_tag;
wire [15:0] io_req_bits_stage1_entry_7_asid;
wire [13:0] io_req_bits_stage1_entry_7_vmid;
wire  io_req_bits_stage1_entry_7_n;
wire [1:0] io_req_bits_stage1_entry_7_pbmt;
wire  io_req_bits_stage1_entry_7_perm_d;
wire  io_req_bits_stage1_entry_7_perm_a;
wire  io_req_bits_stage1_entry_7_perm_g;
wire  io_req_bits_stage1_entry_7_perm_u;
wire  io_req_bits_stage1_entry_7_perm_x;
wire  io_req_bits_stage1_entry_7_perm_w;
wire  io_req_bits_stage1_entry_7_perm_r;
wire [1:0] io_req_bits_stage1_entry_7_level;
wire  io_req_bits_stage1_entry_7_v;
wire [40:0] io_req_bits_stage1_entry_7_ppn;
wire [2:0] io_req_bits_stage1_entry_7_ppn_low;
wire  io_req_bits_stage1_entry_7_pf;
wire  io_req_bits_stage1_entry_7_cf;
assign {io_req_bits_stage1_entry_1_tag,io_req_bits_stage1_entry_1_asid,io_req_bits_stage1_entry_1_vmid,io_req_bits_stage1_entry_1_n,io_req_bits_stage1_entry_1_pbmt,io_req_bits_stage1_entry_1_perm_d,io_req_bits_stage1_entry_1_perm_a,io_req_bits_stage1_entry_1_perm_g,io_req_bits_stage1_entry_1_perm_u,io_req_bits_stage1_entry_1_perm_x,io_req_bits_stage1_entry_1_perm_w,io_req_bits_stage1_entry_1_perm_r,io_req_bits_stage1_entry_1_level,io_req_bits_stage1_entry_1_v,io_req_bits_stage1_entry_1_ppn,io_req_bits_stage1_entry_1_ppn_low,io_req_bits_stage1_entry_1_pf,io_req_bits_stage1_entry_1_cf,io_req_bits_stage1_entry_2_tag,io_req_bits_stage1_entry_2_asid,io_req_bits_stage1_entry_2_vmid,io_req_bits_stage1_entry_2_n,io_req_bits_stage1_entry_2_pbmt,io_req_bits_stage1_entry_2_perm_d,io_req_bits_stage1_entry_2_perm_a,io_req_bits_stage1_entry_2_perm_g,io_req_bits_stage1_entry_2_perm_u,io_req_bits_stage1_entry_2_perm_x,io_req_bits_stage1_entry_2_perm_w,io_req_bits_stage1_entry_2_perm_r,io_req_bits_stage1_entry_2_level,io_req_bits_stage1_entry_2_v,io_req_bits_stage1_entry_2_ppn,io_req_bits_stage1_entry_2_ppn_low,io_req_bits_stage1_entry_2_pf,io_req_bits_stage1_entry_2_cf,io_req_bits_stage1_entry_3_tag,io_req_bits_stage1_entry_3_asid,io_req_bits_stage1_entry_3_vmid,io_req_bits_stage1_entry_3_n,io_req_bits_stage1_entry_3_pbmt,io_req_bits_stage1_entry_3_perm_d,io_req_bits_stage1_entry_3_perm_a,io_req_bits_stage1_entry_3_perm_g,io_req_bits_stage1_entry_3_perm_u,io_req_bits_stage1_entry_3_perm_x,io_req_bits_stage1_entry_3_perm_w,io_req_bits_stage1_entry_3_perm_r,io_req_bits_stage1_entry_3_level,io_req_bits_stage1_entry_3_v,io_req_bits_stage1_entry_3_ppn,io_req_bits_stage1_entry_3_ppn_low,io_req_bits_stage1_entry_3_pf,io_req_bits_stage1_entry_3_cf,io_req_bits_stage1_entry_4_tag,io_req_bits_stage1_entry_4_asid,io_req_bits_stage1_entry_4_vmid,io_req_bits_stage1_entry_4_n,io_req_bits_stage1_entry_4_pbmt,io_req_bits_stage1_entry_4_perm_d,io_req_bits_stage1_entry_4_perm_a,io_req_bits_stage1_entry_4_perm_g,io_req_bits_stage1_entry_4_perm_u,io_req_bits_stage1_entry_4_perm_x,io_req_bits_stage1_entry_4_perm_w,io_req_bits_stage1_entry_4_perm_r,io_req_bits_stage1_entry_4_level,io_req_bits_stage1_entry_4_v,io_req_bits_stage1_entry_4_ppn,io_req_bits_stage1_entry_4_ppn_low,io_req_bits_stage1_entry_4_pf,io_req_bits_stage1_entry_4_cf,io_req_bits_stage1_entry_5_tag,io_req_bits_stage1_entry_5_asid,io_req_bits_stage1_entry_5_vmid,io_req_bits_stage1_entry_5_n,io_req_bits_stage1_entry_5_pbmt,io_req_bits_stage1_entry_5_perm_d,io_req_bits_stage1_entry_5_perm_a,io_req_bits_stage1_entry_5_perm_g,io_req_bits_stage1_entry_5_perm_u,io_req_bits_stage1_entry_5_perm_x,io_req_bits_stage1_entry_5_perm_w,io_req_bits_stage1_entry_5_perm_r,io_req_bits_stage1_entry_5_level,io_req_bits_stage1_entry_5_v,io_req_bits_stage1_entry_5_ppn,io_req_bits_stage1_entry_5_ppn_low,io_req_bits_stage1_entry_5_pf,io_req_bits_stage1_entry_5_cf,io_req_bits_stage1_entry_6_tag,io_req_bits_stage1_entry_6_asid,io_req_bits_stage1_entry_6_vmid,io_req_bits_stage1_entry_6_n,io_req_bits_stage1_entry_6_pbmt,io_req_bits_stage1_entry_6_perm_d,io_req_bits_stage1_entry_6_perm_a,io_req_bits_stage1_entry_6_perm_g,io_req_bits_stage1_entry_6_perm_u,io_req_bits_stage1_entry_6_perm_x,io_req_bits_stage1_entry_6_perm_w,io_req_bits_stage1_entry_6_perm_r,io_req_bits_stage1_entry_6_level,io_req_bits_stage1_entry_6_v,io_req_bits_stage1_entry_6_ppn,io_req_bits_stage1_entry_6_ppn_low,io_req_bits_stage1_entry_6_pf,io_req_bits_stage1_entry_6_cf,io_req_bits_stage1_entry_7_tag,io_req_bits_stage1_entry_7_asid,io_req_bits_stage1_entry_7_vmid,io_req_bits_stage1_entry_7_n,io_req_bits_stage1_entry_7_pbmt,io_req_bits_stage1_entry_7_perm_d,io_req_bits_stage1_entry_7_perm_a,io_req_bits_stage1_entry_7_perm_g,io_req_bits_stage1_entry_7_perm_u,io_req_bits_stage1_entry_7_perm_x,io_req_bits_stage1_entry_7_perm_w,io_req_bits_stage1_entry_7_perm_r,io_req_bits_stage1_entry_7_level,io_req_bits_stage1_entry_7_v,io_req_bits_stage1_entry_7_ppn,io_req_bits_stage1_entry_7_ppn_low,io_req_bits_stage1_entry_7_pf,io_req_bits_stage1_entry_7_cf}=stage_other;
PTW dut(.*);
wire [$bits({io_req_bits_l2Hit,io_req_bits_l3Hit,io_req_bits_req_info_s2xlate,io_req_bits_req_info_source,io_req_bits_req_info_vpn,io_req_bits_stage1Hit,io_req_bits_stage1_entry_0_level,io_req_bits_stage1_entry_0_perm_a,io_req_bits_stage1_entry_0_perm_r,io_req_bits_stage1_entry_0_tag,io_req_bits_stage1_entry_0_v,io_req_bits_stage1_pteidx_0})-1:0] req={io_req_bits_l2Hit,io_req_bits_l3Hit,io_req_bits_req_info_s2xlate,io_req_bits_req_info_source,io_req_bits_req_info_vpn,io_req_bits_stage1Hit,io_req_bits_stage1_entry_0_level,io_req_bits_stage1_entry_0_perm_a,io_req_bits_stage1_entry_0_perm_r,io_req_bits_stage1_entry_0_tag,io_req_bits_stage1_entry_0_v,io_req_bits_stage1_pteidx_0};
wire [$bits({io_resp_bits_resp_entry_0_perm_x,io_resp_bits_resp_entry_0_ppn,io_resp_bits_resp_entry_0_level,io_resp_bits_source,io_resp_bits_s2xlate})-1:0] resp={io_resp_bits_resp_entry_0_perm_x,io_resp_bits_resp_entry_0_ppn,io_resp_bits_resp_entry_0_level,io_resp_bits_source,io_resp_bits_s2xlate};
wire [$bits({io_req_bits_stage1_entry_0_level,io_req_bits_stage1_entry_0_perm_a,io_req_bits_stage1_entry_0_perm_r,io_req_bits_stage1_entry_0_tag,io_req_bits_stage1_entry_0_v,io_req_bits_stage1_pteidx_0})-1:0] hitdata={io_req_bits_stage1_entry_0_level,io_req_bits_stage1_entry_0_perm_a,io_req_bits_stage1_entry_0_perm_r,io_req_bits_stage1_entry_0_tag,io_req_bits_stage1_entry_0_v,io_req_bits_stage1_pteidx_0};
wire [$bits(hitdata)-1:0] bypass={io_resp_bits_resp_entry_0_level,io_resp_bits_resp_entry_0_perm_a,io_resp_bits_resp_entry_0_perm_r,io_resp_bits_resp_entry_0_tag,io_resp_bits_resp_entry_0_v,io_resp_bits_resp_pteidx_0};

wire cancel=io_sfence_valid||io_csr_satp_changed||io_csr_vsatp_changed||io_csr_hgatp_changed||io_csr_priv_virt_changed;
wire fire=io_req_valid&&io_req_ready;
wire waitresp=io_resp_valid&&!io_resp_ready;
wire [41:0] nowid={io_refill_req_info_vpn,io_refill_req_info_source,io_refill_req_info_s2xlate};
wire [41:0] inid={io_req_bits_req_info_vpn,io_req_bits_req_info_source,io_req_bits_req_info_s2xlate};
reg started=0;
reg [41:0] expected;
reg [$bits(req)-1:0] oldreq;
reg [$bits(resp)-1:0] oldresp;
reg [$bits(hitdata)-1:0] entries;
reg active,hit,stall,blocked,flushed,cfseen,gfail,deny,ordinary,pending,havepte;
reg [63:0] pte;
reg [1:0] age;
always @(posedge clock) begin
 if(reset) begin
  started<=1; active<=0; stall<=0; blocked<=0; flushed<=0; age<=0;
  cfseen<=0; gfail<=0; deny<=0; pending<=0; havepte<=0;
 end else begin
  age<={age[0],1'b1};
  blocked<=io_req_valid&&!io_req_ready; oldreq<=req;
  stall<=waitresp&&!cancel; oldresp<=resp; flushed<=cancel;
  if(cancel || (io_resp_valid&&io_resp_ready) || (io_llptw_valid&&io_llptw_ready)) active<=0;
  else if(fire) active<=1;
  if(fire) begin
   expected<=inid; entries<=hitdata; hit<=io_req_bits_stage1Hit;
   ordinary<=!io_req_bits_stage1Hit&&!io_req_bits_bitmapCheck_jmp_bitmap_check&&io_req_bits_req_info_s2xlate==0;
   cfseen<=0; gfail<=0; deny<=0; pending<=0; havepte<=0;
  end else if(active) begin
   if(io_bitmap_resp_ready&&io_bitmap_resp_valid) cfseen<=io_bitmap_resp_bits_cf;
   if(io_hptw_resp_valid&&io_hptw_resp_bits_h_resp_gpf) gfail<=1;
   if(ordinary&&!havepte&&!pending&&(io_pmp_resp_ld||io_pmp_resp_mmio)) deny<=1;
   if(io_mem_req_valid&&io_mem_req_ready) pending<=1;
   if(pending&&io_mem_resp_valid) begin pte<=io_mem_resp_bits; havepte<=1; pending<=0; end
  end
 end
 if(started&&!reset) begin
  // description('[FG-API/FC-REQUEST-CONTRACT/CK-REQ-ACCEPT] No outgoing transaction without an accepted live request.')
  goal_owner: assert (active||(!io_resp_valid&&!io_llptw_valid&&!io_mem_req_valid&&!io_hptw_req_valid&&!io_bitmap_req_valid));
  // description('[FG-API/FC-REQUEST-CONTRACT/CK-REQ-ACCEPT] Reach the owner transaction branch.')
  goal_seen_owner: cover (fire&&!cancel);
  // description('[FG-CORE/FC-STAGE1/CK-S1-HIT] Selected entry zero fields and index match the accepted entries.')
  goal_entries: assert (!(active&&hit&&io_resp_valid)||entries==bypass);
  // description('[FG-CORE/FC-STAGE1/CK-S1-HIT] Reach the entries transaction branch.')
  goal_seen_entries: cover (active&&hit&&io_resp_valid&&entries==bypass);
  // description('[FG-CORE/FC-STAGE2/CK-GWALK] A recorded guest page fault reaches the response.')
  goal_guest: assert (!(active&&gfail&&io_resp_valid)||io_resp_bits_h_resp_gpf);
  // description('[FG-CORE/FC-STAGE2/CK-GWALK] Reach the guest transaction branch.')
  goal_seen_guest: cover (active&&gfail&&io_resp_valid&&io_resp_bits_h_resp_gpf);
  // description('[FG-CORE/FC-LLPTW/CK-LLPTW] Handoff requires a live level one request with matching identity.')
  goal_lower: assert (!io_llptw_valid||(active&&io_refill_level==1&&{io_llptw_bits_req_info_vpn,io_llptw_bits_req_info_source,io_llptw_bits_req_info_s2xlate}==expected));
  // description('[FG-CORE/FC-LLPTW/CK-LLPTW] Reach the lower transaction branch.')
  goal_seen_lower: cover (active&&io_llptw_valid&&io_llptw_ready);
  // description('[FG-CORE/FC-BITMAP/CK-BITMAP] Recorded bitmap failure reaches an ordinary response.')
  goal_bitmap: assert (!(active&&ordinary&&cfseen&&io_resp_valid)||io_resp_bits_resp_entry_0_cf);
  // description('[FG-CORE/FC-BITMAP/CK-BITMAP] Reach the bitmap transaction branch.')
  goal_seen_bitmap: cover (active&&cfseen&&io_resp_valid&&io_resp_bits_resp_entry_0_cf);
  // description('[FG-CORE/FC-PMP/CK-PMP] Denied first ordinary read reports access fault before any PTE return.')
  goal_denied: assert (!(active&&ordinary&&deny&&!havepte&&io_resp_valid)||io_resp_bits_resp_entry_0_af);
  // description('[FG-CORE/FC-PMP/CK-PMP] Reach the denied transaction branch.')
  goal_seen_denied: cover (active&&deny&&io_resp_valid&&io_resp_bits_resp_entry_0_af);
  // description('[FG-RECOVERY/FC-RECOVERY/CK-FLUSH] After cancellation the next sample is ready with no old response.')
  goal_recover: assert (!flushed||(io_req_ready&&!io_resp_valid));
  // description('[FG-RECOVERY/FC-RECOVERY/CK-FLUSH] Reach the recover transaction branch.')
  goal_seen_recover: cover (flushed&&fire&&!io_resp_valid);
 end
end
endmodule
