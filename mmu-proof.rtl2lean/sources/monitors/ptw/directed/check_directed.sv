module Directed(
input  clock,
input  reset,
input  io_sfence_valid,
input [3:0] io_csr_satp_mode,
input  io_csr_satp_changed,
input [3:0] io_csr_vsatp_mode,
input  io_csr_vsatp_changed,
input [3:0] io_csr_hgatp_mode,
input  io_csr_hgatp_changed,
input  io_csr_mbmc_BME,
input  io_csr_priv_virt_changed,
input  io_req_valid,
input [37:0] io_req_bits_req_info_vpn,
input [1:0] io_req_bits_req_info_s2xlate,
input [1:0] io_req_bits_req_info_source,
input  io_req_bits_l3Hit,
input  io_req_bits_l2Hit,
input  io_req_bits_stage1Hit,
input [34:0] io_req_bits_stage1_entry_0_tag,
input  io_req_bits_stage1_entry_0_perm_a,
input  io_req_bits_stage1_entry_0_perm_r,
input [1:0] io_req_bits_stage1_entry_0_level,
input  io_req_bits_stage1_entry_0_v,
input  io_req_bits_stage1_pteidx_0,
input  io_resp_ready,
input  io_llptw_ready,
input  io_hptw_req_ready,
input  io_hptw_resp_valid,
input  io_hptw_resp_bits_h_resp_entry_perm_r,
input  io_hptw_resp_bits_h_resp_gpf,
input  io_hptw_resp_bits_h_resp_gaf,
input  io_mem_req_ready,
input  io_mem_resp_valid,
input [63:0] io_mem_resp_bits,
input  io_pmp_resp_ld,
input  io_pmp_resp_mmio,
input  io_bitmap_req_ready,
input  io_bitmap_resp_valid,
input  io_bitmap_resp_bits_cf
);
wire [15:0] io_csr_satp_asid = '0;
wire [43:0] io_csr_satp_ppn = '0;
wire [15:0] io_csr_vsatp_asid = '0;
wire [43:0] io_csr_vsatp_ppn = '0;
wire [15:0] io_csr_hgatp_vmid = '0;
wire  io_csr_mbmc_CMODE = '0;
wire  io_csr_mPBMTE = '0;
wire  io_csr_hPBMTE = '0;
wire [43:0] io_req_bits_ppn = '0;
wire [15:0] io_req_bits_stage1_entry_0_asid = '0;
wire [13:0] io_req_bits_stage1_entry_0_vmid = '0;
wire  io_req_bits_stage1_entry_0_n = '0;
wire [1:0] io_req_bits_stage1_entry_0_pbmt = '0;
wire  io_req_bits_stage1_entry_0_perm_d = '0;
wire  io_req_bits_stage1_entry_0_perm_g = '0;
wire  io_req_bits_stage1_entry_0_perm_u = '0;
wire  io_req_bits_stage1_entry_0_perm_x = '0;
wire  io_req_bits_stage1_entry_0_perm_w = '0;
wire [40:0] io_req_bits_stage1_entry_0_ppn = '0;
wire [2:0] io_req_bits_stage1_entry_0_ppn_low = '0;
wire  io_req_bits_stage1_entry_0_pf = '0;
wire  io_req_bits_stage1_entry_0_cf = '0;
wire [34:0] io_req_bits_stage1_entry_1_tag = '0;
wire [15:0] io_req_bits_stage1_entry_1_asid = '0;
wire [13:0] io_req_bits_stage1_entry_1_vmid = '0;
wire  io_req_bits_stage1_entry_1_n = '0;
wire [1:0] io_req_bits_stage1_entry_1_pbmt = '0;
wire  io_req_bits_stage1_entry_1_perm_d = '0;
wire  io_req_bits_stage1_entry_1_perm_a = '0;
wire  io_req_bits_stage1_entry_1_perm_g = '0;
wire  io_req_bits_stage1_entry_1_perm_u = '0;
wire  io_req_bits_stage1_entry_1_perm_x = '0;
wire  io_req_bits_stage1_entry_1_perm_w = '0;
wire  io_req_bits_stage1_entry_1_perm_r = '0;
wire [1:0] io_req_bits_stage1_entry_1_level = '0;
wire  io_req_bits_stage1_entry_1_v = '0;
wire [40:0] io_req_bits_stage1_entry_1_ppn = '0;
wire [2:0] io_req_bits_stage1_entry_1_ppn_low = '0;
wire  io_req_bits_stage1_entry_1_pf = '0;
wire  io_req_bits_stage1_entry_1_cf = '0;
wire [34:0] io_req_bits_stage1_entry_2_tag = '0;
wire [15:0] io_req_bits_stage1_entry_2_asid = '0;
wire [13:0] io_req_bits_stage1_entry_2_vmid = '0;
wire  io_req_bits_stage1_entry_2_n = '0;
wire [1:0] io_req_bits_stage1_entry_2_pbmt = '0;
wire  io_req_bits_stage1_entry_2_perm_d = '0;
wire  io_req_bits_stage1_entry_2_perm_a = '0;
wire  io_req_bits_stage1_entry_2_perm_g = '0;
wire  io_req_bits_stage1_entry_2_perm_u = '0;
wire  io_req_bits_stage1_entry_2_perm_x = '0;
wire  io_req_bits_stage1_entry_2_perm_w = '0;
wire  io_req_bits_stage1_entry_2_perm_r = '0;
wire [1:0] io_req_bits_stage1_entry_2_level = '0;
wire  io_req_bits_stage1_entry_2_v = '0;
wire [40:0] io_req_bits_stage1_entry_2_ppn = '0;
wire [2:0] io_req_bits_stage1_entry_2_ppn_low = '0;
wire  io_req_bits_stage1_entry_2_pf = '0;
wire  io_req_bits_stage1_entry_2_cf = '0;
wire [34:0] io_req_bits_stage1_entry_3_tag = '0;
wire [15:0] io_req_bits_stage1_entry_3_asid = '0;
wire [13:0] io_req_bits_stage1_entry_3_vmid = '0;
wire  io_req_bits_stage1_entry_3_n = '0;
wire [1:0] io_req_bits_stage1_entry_3_pbmt = '0;
wire  io_req_bits_stage1_entry_3_perm_d = '0;
wire  io_req_bits_stage1_entry_3_perm_a = '0;
wire  io_req_bits_stage1_entry_3_perm_g = '0;
wire  io_req_bits_stage1_entry_3_perm_u = '0;
wire  io_req_bits_stage1_entry_3_perm_x = '0;
wire  io_req_bits_stage1_entry_3_perm_w = '0;
wire  io_req_bits_stage1_entry_3_perm_r = '0;
wire [1:0] io_req_bits_stage1_entry_3_level = '0;
wire  io_req_bits_stage1_entry_3_v = '0;
wire [40:0] io_req_bits_stage1_entry_3_ppn = '0;
wire [2:0] io_req_bits_stage1_entry_3_ppn_low = '0;
wire  io_req_bits_stage1_entry_3_pf = '0;
wire  io_req_bits_stage1_entry_3_cf = '0;
wire [34:0] io_req_bits_stage1_entry_4_tag = '0;
wire [15:0] io_req_bits_stage1_entry_4_asid = '0;
wire [13:0] io_req_bits_stage1_entry_4_vmid = '0;
wire  io_req_bits_stage1_entry_4_n = '0;
wire [1:0] io_req_bits_stage1_entry_4_pbmt = '0;
wire  io_req_bits_stage1_entry_4_perm_d = '0;
wire  io_req_bits_stage1_entry_4_perm_a = '0;
wire  io_req_bits_stage1_entry_4_perm_g = '0;
wire  io_req_bits_stage1_entry_4_perm_u = '0;
wire  io_req_bits_stage1_entry_4_perm_x = '0;
wire  io_req_bits_stage1_entry_4_perm_w = '0;
wire  io_req_bits_stage1_entry_4_perm_r = '0;
wire [1:0] io_req_bits_stage1_entry_4_level = '0;
wire  io_req_bits_stage1_entry_4_v = '0;
wire [40:0] io_req_bits_stage1_entry_4_ppn = '0;
wire [2:0] io_req_bits_stage1_entry_4_ppn_low = '0;
wire  io_req_bits_stage1_entry_4_pf = '0;
wire  io_req_bits_stage1_entry_4_cf = '0;
wire [34:0] io_req_bits_stage1_entry_5_tag = '0;
wire [15:0] io_req_bits_stage1_entry_5_asid = '0;
wire [13:0] io_req_bits_stage1_entry_5_vmid = '0;
wire  io_req_bits_stage1_entry_5_n = '0;
wire [1:0] io_req_bits_stage1_entry_5_pbmt = '0;
wire  io_req_bits_stage1_entry_5_perm_d = '0;
wire  io_req_bits_stage1_entry_5_perm_a = '0;
wire  io_req_bits_stage1_entry_5_perm_g = '0;
wire  io_req_bits_stage1_entry_5_perm_u = '0;
wire  io_req_bits_stage1_entry_5_perm_x = '0;
wire  io_req_bits_stage1_entry_5_perm_w = '0;
wire  io_req_bits_stage1_entry_5_perm_r = '0;
wire [1:0] io_req_bits_stage1_entry_5_level = '0;
wire  io_req_bits_stage1_entry_5_v = '0;
wire [40:0] io_req_bits_stage1_entry_5_ppn = '0;
wire [2:0] io_req_bits_stage1_entry_5_ppn_low = '0;
wire  io_req_bits_stage1_entry_5_pf = '0;
wire  io_req_bits_stage1_entry_5_cf = '0;
wire [34:0] io_req_bits_stage1_entry_6_tag = '0;
wire [15:0] io_req_bits_stage1_entry_6_asid = '0;
wire [13:0] io_req_bits_stage1_entry_6_vmid = '0;
wire  io_req_bits_stage1_entry_6_n = '0;
wire [1:0] io_req_bits_stage1_entry_6_pbmt = '0;
wire  io_req_bits_stage1_entry_6_perm_d = '0;
wire  io_req_bits_stage1_entry_6_perm_a = '0;
wire  io_req_bits_stage1_entry_6_perm_g = '0;
wire  io_req_bits_stage1_entry_6_perm_u = '0;
wire  io_req_bits_stage1_entry_6_perm_x = '0;
wire  io_req_bits_stage1_entry_6_perm_w = '0;
wire  io_req_bits_stage1_entry_6_perm_r = '0;
wire [1:0] io_req_bits_stage1_entry_6_level = '0;
wire  io_req_bits_stage1_entry_6_v = '0;
wire [40:0] io_req_bits_stage1_entry_6_ppn = '0;
wire [2:0] io_req_bits_stage1_entry_6_ppn_low = '0;
wire  io_req_bits_stage1_entry_6_pf = '0;
wire  io_req_bits_stage1_entry_6_cf = '0;
wire [34:0] io_req_bits_stage1_entry_7_tag = '0;
wire [15:0] io_req_bits_stage1_entry_7_asid = '0;
wire [13:0] io_req_bits_stage1_entry_7_vmid = '0;
wire  io_req_bits_stage1_entry_7_n = '0;
wire [1:0] io_req_bits_stage1_entry_7_pbmt = '0;
wire  io_req_bits_stage1_entry_7_perm_d = '0;
wire  io_req_bits_stage1_entry_7_perm_a = '0;
wire  io_req_bits_stage1_entry_7_perm_g = '0;
wire  io_req_bits_stage1_entry_7_perm_u = '0;
wire  io_req_bits_stage1_entry_7_perm_x = '0;
wire  io_req_bits_stage1_entry_7_perm_w = '0;
wire  io_req_bits_stage1_entry_7_perm_r = '0;
wire [1:0] io_req_bits_stage1_entry_7_level = '0;
wire  io_req_bits_stage1_entry_7_v = '0;
wire [40:0] io_req_bits_stage1_entry_7_ppn = '0;
wire [2:0] io_req_bits_stage1_entry_7_ppn_low = '0;
wire  io_req_bits_stage1_entry_7_pf = '0;
wire  io_req_bits_stage1_entry_7_cf = '0;
wire  io_req_bits_stage1_pteidx_1 = '0;
wire  io_req_bits_stage1_pteidx_2 = '0;
wire  io_req_bits_stage1_pteidx_3 = '0;
wire  io_req_bits_stage1_pteidx_4 = '0;
wire  io_req_bits_stage1_pteidx_5 = '0;
wire  io_req_bits_stage1_pteidx_6 = '0;
wire  io_req_bits_stage1_pteidx_7 = '0;
wire  io_req_bits_stage1_not_super = '0;
wire  io_req_bits_bitmapCheck_jmp_bitmap_check = '0;
wire [63:0] io_req_bits_bitmapCheck_pte = '0;
wire [1:0] io_req_bits_bitmapCheck_SPlevel = '0;
wire [37:0] io_hptw_resp_bits_h_resp_entry_tag = '0;
wire [13:0] io_hptw_resp_bits_h_resp_entry_vmid = '0;
wire  io_hptw_resp_bits_h_resp_entry_n = '0;
wire [1:0] io_hptw_resp_bits_h_resp_entry_pbmt = '0;
wire [37:0] io_hptw_resp_bits_h_resp_entry_ppn = '0;
wire  io_hptw_resp_bits_h_resp_entry_perm_d = '0;
wire  io_hptw_resp_bits_h_resp_entry_perm_a = '0;
wire  io_hptw_resp_bits_h_resp_entry_perm_x = '0;
wire  io_hptw_resp_bits_h_resp_entry_perm_w = '0;
wire [1:0] io_hptw_resp_bits_h_resp_entry_level = '0;
wire  io_mem_mask = '0;
wire  io_req_ready;
wire  io_resp_valid;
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
wire  io_resp_bits_resp_entry_0_af;
wire  io_resp_bits_resp_entry_0_pf;
wire  io_resp_bits_resp_entry_0_cf;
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
wire  io_resp_bits_h_resp_gpf;
wire  io_resp_bits_h_resp_gaf;
wire  io_llptw_valid;
wire [37:0] io_llptw_bits_req_info_vpn;
wire [1:0] io_llptw_bits_req_info_s2xlate;
wire [1:0] io_llptw_bits_req_info_source;
wire  io_hptw_req_valid;
wire [1:0] io_hptw_req_bits_source;
wire [43:0] io_hptw_req_bits_gvpn;
wire  io_mem_req_valid;
wire [47:0] io_mem_req_bits_addr;
wire [47:0] io_pmp_req_bits_addr;
wire [37:0] io_refill_req_info_vpn;
wire [1:0] io_refill_req_info_s2xlate;
wire [1:0] io_refill_req_info_source;
wire [1:0] io_refill_level;
wire  io_bitmap_req_valid;
wire [35:0] io_bitmap_req_bits_bmppn;
wire [37:0] io_bitmap_req_bits_vpn;
wire [1:0] io_bitmap_req_bits_level;
wire [1:0] io_bitmap_req_bits_s2xlate;
wire  io_bitmap_req_bits_n;
wire  io_bitmap_resp_ready;
wire [5:0] io_perf_0_value;
wire [5:0] io_perf_1_value;
wire [5:0] io_perf_2_value;
wire [5:0] io_perf_3_value;
wire [5:0] io_perf_4_value;
wire [5:0] io_perf_5_value;
wire [5:0] io_perf_6_value;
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
  // description('[FG-API/FC-REQUEST-CONTRACT/CK-API-INPUT] Continuing stalled request keeps its payload.')
  env_payload: assume (!blocked||!io_req_valid||oldreq==req);
  // description('[FG-API/FC-REQUEST-CONTRACT/CK-REQ-ACCEPT] No outgoing transaction without an accepted live request.')
  goal_owner: assert (active||(!io_resp_valid&&!io_llptw_valid&&!io_mem_req_valid&&!io_hptw_req_valid&&!io_bitmap_req_valid));
  // description('[FG-CORE/FC-REFILL/CK-REFILL] Refill identity matches the accepted request until retirement.')
  goal_context: assert (!active||expected==nowid);
  // description('[FG-CORE/FC-STAGE1/CK-S1-HIT] Selected entry zero fields and index match the accepted entries.')
  goal_entries: assert (!(active&&hit&&io_resp_valid)||entries==bypass);
  // description('[FG-CORE/FC-STAGE1/CK-S1-WALK] Aligned readable leaf returns the recorded PPN and read permission without page fault.')
  goal_leaf: assert (!(active&&ordinary&&havepte&&io_resp_valid&&pte[7:0]==8'hc3&&pte[63:46]==0&&pte[36:10]==0)||({io_resp_bits_resp_entry_0_ppn,io_resp_bits_resp_entry_0_ppn_low}==pte[53:10]&&io_resp_bits_resp_entry_0_perm_r&&!io_resp_bits_resp_entry_0_pf));
  // description('[FG-CORE/FC-STAGE2/CK-GWALK] A recorded guest page fault reaches the response.')
  goal_guest: assert (!(active&&gfail&&io_resp_valid)||io_resp_bits_h_resp_gpf);
  // description('[FG-CORE/FC-LLPTW/CK-LLPTW] Handoff requires a live level one request with matching identity.')
  goal_lower: assert (!io_llptw_valid||(active&&io_refill_level==1&&{io_llptw_bits_req_info_vpn,io_llptw_bits_req_info_source,io_llptw_bits_req_info_s2xlate}==expected));
  // description('[FG-CORE/FC-BITMAP/CK-BITMAP] Recorded bitmap failure reaches an ordinary response.')
  goal_bitmap: assert (!(active&&ordinary&&cfseen&&io_resp_valid)||io_resp_bits_resp_entry_0_cf);
  // description('[FG-CORE/FC-PMP/CK-PMP] Denied first ordinary read reports access fault before any PTE return.')
  goal_denied: assert (!(active&&ordinary&&deny&&!havepte&&io_resp_valid)||io_resp_bits_resp_entry_0_af);
  // description('[FG-CORE/FC-RESPONSE/CK-RESP-RESULT] A stalled response retains valid, X permission, upper PPN, level and identity until handshake or cancellation takes effect.')
  goal_hold: assert (!stall||(io_resp_valid&&oldresp==resp));
  // description('[FG-RECOVERY/FC-RECOVERY/CK-FLUSH] After cancellation the next sample is ready with no old response.')
  goal_recover: assert (!flushed||(io_req_ready&&!io_resp_valid));
  // description('[FG-RECOVERY/FC-RECOVERY/CK-FLUSH] Request accepted immediately after cancellation.')
  goal_restart: cover (flushed&&fire&&!io_resp_valid);
  // description('[FG-CORE/FC-STAGE1/CK-COVER-BOUNDARY] Active response backpressure at entry zero level 0.')
  goal_level0: cover (active&&!cancel&&waitresp&&io_resp_bits_resp_entry_0_level==0);
  // description('[FG-CORE/FC-STAGE1/CK-COVER-BOUNDARY] Active response backpressure at entry zero level 1.')
  goal_level1: cover (active&&!cancel&&waitresp&&io_resp_bits_resp_entry_0_level==1);
  // description('[FG-CORE/FC-STAGE1/CK-COVER-BOUNDARY] Active response backpressure at entry zero level 2.')
  goal_level2: cover (active&&!cancel&&waitresp&&io_resp_bits_resp_entry_0_level==2);
  // description('[FG-CORE/FC-STAGE1/CK-COVER-BOUNDARY] Active response backpressure at entry zero level 3.')
  goal_level3: cover (active&&!cancel&&waitresp&&io_resp_bits_resp_entry_0_level==3);
  // description('[FG-OBSERVE/FC-PERF/CK-PERF] Performance output 0 pulses after pipeline warmup.')
  goal_perf0: cover (age==3&&io_perf_0_value==1);
  // description('[FG-OBSERVE/FC-PERF/CK-PERF] Performance output 1 pulses after pipeline warmup.')
  goal_perf1: cover (age==3&&io_perf_1_value==1);
  // description('[FG-OBSERVE/FC-PERF/CK-PERF] Performance output 2 pulses after pipeline warmup.')
  goal_perf2: cover (age==3&&io_perf_2_value==1);
  // description('[FG-OBSERVE/FC-PERF/CK-PERF] Performance output 3 pulses after pipeline warmup.')
  goal_perf3: cover (age==3&&io_perf_3_value==1);
  // description('[FG-OBSERVE/FC-PERF/CK-PERF] Performance output 4 pulses after pipeline warmup.')
  goal_perf4: cover (age==3&&io_perf_4_value==1);
  // description('[FG-OBSERVE/FC-PERF/CK-PERF] Performance output 5 pulses after pipeline warmup.')
  goal_perf5: cover (age==3&&io_perf_5_value==1);
  // description('[FG-OBSERVE/FC-PERF/CK-PERF] Performance output 6 pulses after pipeline warmup.')
  goal_perf6: cover (age==3&&io_perf_6_value==1);
 end
end
endmodule
