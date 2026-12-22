import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «io_csr_hgatp_changed» : BitVec 1
  «io_csr_hgatp_mode» : BitVec 4
  «io_csr_hgatp_vmid» : BitVec 16
  «io_csr_mbmc_BME» : BitVec 1
  «io_csr_mbmc_CMODE» : BitVec 1
  «io_csr_pmm_henvcfg» : BitVec 2
  «io_csr_pmm_hstatus» : BitVec 2
  «io_csr_pmm_menvcfg» : BitVec 2
  «io_csr_pmm_mseccfg» : BitVec 2
  «io_csr_pmm_senvcfg» : BitVec 2
  «io_csr_priv_dmode» : BitVec 2
  «io_csr_priv_fenceVirt» : BitVec 1
  «io_csr_priv_imode» : BitVec 2
  «io_csr_priv_mxr» : BitVec 1
  «io_csr_priv_spvp» : BitVec 1
  «io_csr_priv_sum» : BitVec 1
  «io_csr_priv_virt» : BitVec 1
  «io_csr_priv_virt_changed» : BitVec 1
  «io_csr_priv_vmxr» : BitVec 1
  «io_csr_priv_vsum» : BitVec 1
  «io_csr_satp_asid» : BitVec 16
  «io_csr_satp_changed» : BitVec 1
  «io_csr_satp_mode» : BitVec 4
  «io_csr_vsatp_asid» : BitVec 16
  «io_csr_vsatp_changed» : BitVec 1
  «io_csr_vsatp_mode» : BitVec 4
  «io_ptw_resp_bits_getGpa» : BitVec 1
  «io_ptw_resp_bits_s1_addr_low» : BitVec 3
  «io_ptw_resp_bits_s1_af» : BitVec 1
  «io_ptw_resp_bits_s1_entry_asid» : BitVec 16
  «io_ptw_resp_bits_s1_entry_level» : BitVec 2
  «io_ptw_resp_bits_s1_entry_n» : BitVec 1
  «io_ptw_resp_bits_s1_entry_pbmt» : BitVec 2
  «io_ptw_resp_bits_s1_entry_perm_a» : BitVec 1
  «io_ptw_resp_bits_s1_entry_perm_d» : BitVec 1
  «io_ptw_resp_bits_s1_entry_perm_g» : BitVec 1
  «io_ptw_resp_bits_s1_entry_perm_r» : BitVec 1
  «io_ptw_resp_bits_s1_entry_perm_u» : BitVec 1
  «io_ptw_resp_bits_s1_entry_perm_w» : BitVec 1
  «io_ptw_resp_bits_s1_entry_perm_x» : BitVec 1
  «io_ptw_resp_bits_s1_entry_ppn» : BitVec 41
  «io_ptw_resp_bits_s1_entry_tag» : BitVec 35
  «io_ptw_resp_bits_s1_entry_v» : BitVec 1
  «io_ptw_resp_bits_s1_entry_vmid» : BitVec 14
  «io_ptw_resp_bits_s1_pf» : BitVec 1
  «io_ptw_resp_bits_s1_ppn_low_0» : BitVec 3
  «io_ptw_resp_bits_s1_ppn_low_1» : BitVec 3
  «io_ptw_resp_bits_s1_ppn_low_2» : BitVec 3
  «io_ptw_resp_bits_s1_ppn_low_3» : BitVec 3
  «io_ptw_resp_bits_s1_ppn_low_4» : BitVec 3
  «io_ptw_resp_bits_s1_ppn_low_5» : BitVec 3
  «io_ptw_resp_bits_s1_ppn_low_6» : BitVec 3
  «io_ptw_resp_bits_s1_ppn_low_7» : BitVec 3
  «io_ptw_resp_bits_s1_pteidx_0» : BitVec 1
  «io_ptw_resp_bits_s1_pteidx_1» : BitVec 1
  «io_ptw_resp_bits_s1_pteidx_2» : BitVec 1
  «io_ptw_resp_bits_s1_pteidx_3» : BitVec 1
  «io_ptw_resp_bits_s1_pteidx_4» : BitVec 1
  «io_ptw_resp_bits_s1_pteidx_5» : BitVec 1
  «io_ptw_resp_bits_s1_pteidx_6» : BitVec 1
  «io_ptw_resp_bits_s1_pteidx_7» : BitVec 1
  «io_ptw_resp_bits_s1_valididx_0» : BitVec 1
  «io_ptw_resp_bits_s1_valididx_1» : BitVec 1
  «io_ptw_resp_bits_s1_valididx_2» : BitVec 1
  «io_ptw_resp_bits_s1_valididx_3» : BitVec 1
  «io_ptw_resp_bits_s1_valididx_4» : BitVec 1
  «io_ptw_resp_bits_s1_valididx_5» : BitVec 1
  «io_ptw_resp_bits_s1_valididx_6» : BitVec 1
  «io_ptw_resp_bits_s1_valididx_7» : BitVec 1
  «io_ptw_resp_bits_s2_entry_level» : BitVec 2
  «io_ptw_resp_bits_s2_entry_n» : BitVec 1
  «io_ptw_resp_bits_s2_entry_pbmt» : BitVec 2
  «io_ptw_resp_bits_s2_entry_perm_a» : BitVec 1
  «io_ptw_resp_bits_s2_entry_perm_d» : BitVec 1
  «io_ptw_resp_bits_s2_entry_perm_r» : BitVec 1
  «io_ptw_resp_bits_s2_entry_perm_w» : BitVec 1
  «io_ptw_resp_bits_s2_entry_perm_x» : BitVec 1
  «io_ptw_resp_bits_s2_entry_ppn» : BitVec 38
  «io_ptw_resp_bits_s2_entry_tag» : BitVec 38
  «io_ptw_resp_bits_s2_entry_vmid» : BitVec 14
  «io_ptw_resp_bits_s2_gaf» : BitVec 1
  «io_ptw_resp_bits_s2_gpf» : BitVec 1
  «io_ptw_resp_bits_s2xlate» : BitVec 2
  «io_ptw_resp_valid» : BitVec 1
  «io_redirect_bits_level» : BitVec 1
  «io_redirect_bits_robIdx_flag» : BitVec 1
  «io_redirect_bits_robIdx_isFormer» : BitVec 1
  «io_redirect_bits_robIdx_value» : BitVec 8
  «io_redirect_valid» : BitVec 1
  «io_requestor_0_req_bits_isPrefetch» : BitVec 1
  «io_requestor_0_req_bits_vaddr» : BitVec 50
  «io_requestor_0_req_valid» : BitVec 1
  «io_requestor_1_req_bits_isPrefetch» : BitVec 1
  «io_requestor_1_req_bits_vaddr» : BitVec 50
  «io_requestor_1_req_valid» : BitVec 1
  «io_requestor_2_req_bits_isPrefetch» : BitVec 1
  «io_requestor_2_req_bits_vaddr» : BitVec 50
  «io_requestor_2_req_valid» : BitVec 1
  «io_robPendingPtr_flag» : BitVec 1
  «io_robPendingPtr_isFormer» : BitVec 1
  «io_robPendingPtr_value» : BitVec 8
  «io_sfence_bits_addr» : BitVec 50
  «io_sfence_bits_hg» : BitVec 1
  «io_sfence_bits_hv» : BitVec 1
  «io_sfence_bits_id» : BitVec 16
  «io_sfence_bits_rs1» : BitVec 1
  «io_sfence_bits_rs2» : BitVec 1
  «io_sfence_valid» : BitVec 1
  «reset» : BitVec 1
  deriving Repr, Inhabited

structure Outputs where
  deriving Repr, Inhabited

structure State where
  regs : BitVec 26

structure Frame where
  outputs : Outputs
  events : Array RTL2Lean.Event
  enabledAssertions : Array Bool
  deriving Repr, Inhabited

def initialState (unconstrained : BitVec 26 := 0) : State :=
  { regs := (unconstrained &&& BitVec.ofNat _ 0x3f9ffff) }

def init (state : State) : Prop :=
  (state.regs &&& BitVec.ofNat _ 0x60000) = BitVec.ofNat _ 0x0

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
private def evaluate (clockEdge : Bool) (state : State) (input : Inputs) : State × Frame :=
  let n137 := input.«io_csr_hgatp_changed».getLsbD 0
  let n117 := input.«io_csr_hgatp_mode».getLsbD 0
  let n118 := input.«io_csr_hgatp_mode».getLsbD 1
  let n119 := input.«io_csr_hgatp_mode».getLsbD 2
  let n120 := input.«io_csr_hgatp_mode».getLsbD 3
  let n121 := input.«io_csr_hgatp_vmid».getLsbD 0
  let n122 := input.«io_csr_hgatp_vmid».getLsbD 1
  let n123 := input.«io_csr_hgatp_vmid».getLsbD 2
  let n124 := input.«io_csr_hgatp_vmid».getLsbD 3
  let n125 := input.«io_csr_hgatp_vmid».getLsbD 4
  let n126 := input.«io_csr_hgatp_vmid».getLsbD 5
  let n127 := input.«io_csr_hgatp_vmid».getLsbD 6
  let n128 := input.«io_csr_hgatp_vmid».getLsbD 7
  let n129 := input.«io_csr_hgatp_vmid».getLsbD 8
  let n130 := input.«io_csr_hgatp_vmid».getLsbD 9
  let n131 := input.«io_csr_hgatp_vmid».getLsbD 10
  let n132 := input.«io_csr_hgatp_vmid».getLsbD 11
  let n133 := input.«io_csr_hgatp_vmid».getLsbD 12
  let n134 := input.«io_csr_hgatp_vmid».getLsbD 13
  let n135 := input.«io_csr_hgatp_vmid».getLsbD 14
  let n136 := input.«io_csr_hgatp_vmid».getLsbD 15
  let n138 := input.«io_csr_mbmc_BME».getLsbD 0
  let n139 := input.«io_csr_mbmc_CMODE».getLsbD 0
  let n156 := input.«io_csr_pmm_henvcfg».getLsbD 0
  let n157 := input.«io_csr_pmm_henvcfg».getLsbD 1
  let n158 := input.«io_csr_pmm_hstatus».getLsbD 0
  let n159 := input.«io_csr_pmm_hstatus».getLsbD 1
  let n154 := input.«io_csr_pmm_menvcfg».getLsbD 0
  let n155 := input.«io_csr_pmm_menvcfg».getLsbD 1
  let n152 := input.«io_csr_pmm_mseccfg».getLsbD 0
  let n153 := input.«io_csr_pmm_mseccfg».getLsbD 1
  let n160 := input.«io_csr_pmm_senvcfg».getLsbD 0
  let n161 := input.«io_csr_pmm_senvcfg».getLsbD 1
  let n150 := input.«io_csr_priv_dmode».getLsbD 0
  let n151 := input.«io_csr_priv_dmode».getLsbD 1
  let n146 := input.«io_csr_priv_fenceVirt».getLsbD 0
  let n148 := input.«io_csr_priv_imode».getLsbD 0
  let n149 := input.«io_csr_priv_imode».getLsbD 1
  let n140 := input.«io_csr_priv_mxr».getLsbD 0
  let n147 := input.«io_csr_priv_spvp».getLsbD 0
  let n141 := input.«io_csr_priv_sum».getLsbD 0
  let n144 := input.«io_csr_priv_virt».getLsbD 0
  let n145 := input.«io_csr_priv_virt_changed».getLsbD 0
  let n142 := input.«io_csr_priv_vmxr».getLsbD 0
  let n143 := input.«io_csr_priv_vsum».getLsbD 0
  let n79 := input.«io_csr_satp_asid».getLsbD 0
  let n80 := input.«io_csr_satp_asid».getLsbD 1
  let n81 := input.«io_csr_satp_asid».getLsbD 2
  let n82 := input.«io_csr_satp_asid».getLsbD 3
  let n83 := input.«io_csr_satp_asid».getLsbD 4
  let n84 := input.«io_csr_satp_asid».getLsbD 5
  let n85 := input.«io_csr_satp_asid».getLsbD 6
  let n86 := input.«io_csr_satp_asid».getLsbD 7
  let n87 := input.«io_csr_satp_asid».getLsbD 8
  let n88 := input.«io_csr_satp_asid».getLsbD 9
  let n89 := input.«io_csr_satp_asid».getLsbD 10
  let n90 := input.«io_csr_satp_asid».getLsbD 11
  let n91 := input.«io_csr_satp_asid».getLsbD 12
  let n92 := input.«io_csr_satp_asid».getLsbD 13
  let n93 := input.«io_csr_satp_asid».getLsbD 14
  let n94 := input.«io_csr_satp_asid».getLsbD 15
  let n95 := input.«io_csr_satp_changed».getLsbD 0
  let n75 := input.«io_csr_satp_mode».getLsbD 0
  let n76 := input.«io_csr_satp_mode».getLsbD 1
  let n77 := input.«io_csr_satp_mode».getLsbD 2
  let n78 := input.«io_csr_satp_mode».getLsbD 3
  let n100 := input.«io_csr_vsatp_asid».getLsbD 0
  let n101 := input.«io_csr_vsatp_asid».getLsbD 1
  let n102 := input.«io_csr_vsatp_asid».getLsbD 2
  let n103 := input.«io_csr_vsatp_asid».getLsbD 3
  let n104 := input.«io_csr_vsatp_asid».getLsbD 4
  let n105 := input.«io_csr_vsatp_asid».getLsbD 5
  let n106 := input.«io_csr_vsatp_asid».getLsbD 6
  let n107 := input.«io_csr_vsatp_asid».getLsbD 7
  let n108 := input.«io_csr_vsatp_asid».getLsbD 8
  let n109 := input.«io_csr_vsatp_asid».getLsbD 9
  let n110 := input.«io_csr_vsatp_asid».getLsbD 10
  let n111 := input.«io_csr_vsatp_asid».getLsbD 11
  let n112 := input.«io_csr_vsatp_asid».getLsbD 12
  let n113 := input.«io_csr_vsatp_asid».getLsbD 13
  let n114 := input.«io_csr_vsatp_asid».getLsbD 14
  let n115 := input.«io_csr_vsatp_asid».getLsbD 15
  let n116 := input.«io_csr_vsatp_changed».getLsbD 0
  let n96 := input.«io_csr_vsatp_mode».getLsbD 0
  let n97 := input.«io_csr_vsatp_mode».getLsbD 1
  let n98 := input.«io_csr_vsatp_mode».getLsbD 2
  let n99 := input.«io_csr_vsatp_mode».getLsbD 3
  let n599 := input.«io_ptw_resp_bits_getGpa».getLsbD 0
  let n452 := input.«io_ptw_resp_bits_s1_addr_low».getLsbD 0
  let n453 := input.«io_ptw_resp_bits_s1_addr_low».getLsbD 1
  let n454 := input.«io_ptw_resp_bits_s1_addr_low».getLsbD 2
  let n496 := input.«io_ptw_resp_bits_s1_af».getLsbD 0
  let n368 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 0
  let n369 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 1
  let n370 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 2
  let n371 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 3
  let n372 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 4
  let n373 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 5
  let n374 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 6
  let n375 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 7
  let n376 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 8
  let n377 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 9
  let n378 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 10
  let n379 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 11
  let n380 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 12
  let n381 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 13
  let n382 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 14
  let n383 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 15
  let n408 := input.«io_ptw_resp_bits_s1_entry_level».getLsbD 0
  let n409 := input.«io_ptw_resp_bits_s1_entry_level».getLsbD 1
  let n398 := input.«io_ptw_resp_bits_s1_entry_n».getLsbD 0
  let n399 := input.«io_ptw_resp_bits_s1_entry_pbmt».getLsbD 0
  let n400 := input.«io_ptw_resp_bits_s1_entry_pbmt».getLsbD 1
  let n402 := input.«io_ptw_resp_bits_s1_entry_perm_a».getLsbD 0
  let n401 := input.«io_ptw_resp_bits_s1_entry_perm_d».getLsbD 0
  let n403 := input.«io_ptw_resp_bits_s1_entry_perm_g».getLsbD 0
  let n407 := input.«io_ptw_resp_bits_s1_entry_perm_r».getLsbD 0
  let n404 := input.«io_ptw_resp_bits_s1_entry_perm_u».getLsbD 0
  let n406 := input.«io_ptw_resp_bits_s1_entry_perm_w».getLsbD 0
  let n405 := input.«io_ptw_resp_bits_s1_entry_perm_x».getLsbD 0
  let n411 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 0
  let n412 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 1
  let n413 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 2
  let n414 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 3
  let n415 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 4
  let n416 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 5
  let n417 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 6
  let n418 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 7
  let n419 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 8
  let n420 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 9
  let n421 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 10
  let n422 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 11
  let n423 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 12
  let n424 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 13
  let n425 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 14
  let n426 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 15
  let n427 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 16
  let n428 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 17
  let n429 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 18
  let n430 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 19
  let n431 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 20
  let n432 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 21
  let n433 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 22
  let n434 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 23
  let n435 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 24
  let n436 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 25
  let n437 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 26
  let n438 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 27
  let n439 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 28
  let n440 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 29
  let n441 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 30
  let n442 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 31
  let n443 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 32
  let n444 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 33
  let n445 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 34
  let n446 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 35
  let n447 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 36
  let n448 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 37
  let n449 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 38
  let n450 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 39
  let n451 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 40
  let n333 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 0
  let n334 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 1
  let n335 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 2
  let n336 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 3
  let n337 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 4
  let n338 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 5
  let n339 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 6
  let n340 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 7
  let n341 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 8
  let n342 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 9
  let n343 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 10
  let n344 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 11
  let n345 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 12
  let n346 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 13
  let n347 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 14
  let n348 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 15
  let n349 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 16
  let n350 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 17
  let n351 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 18
  let n352 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 19
  let n353 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 20
  let n354 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 21
  let n355 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 22
  let n356 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 23
  let n357 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 24
  let n358 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 25
  let n359 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 26
  let n360 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 27
  let n361 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 28
  let n362 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 29
  let n363 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 30
  let n364 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 31
  let n365 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 32
  let n366 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 33
  let n367 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 34
  let n410 := input.«io_ptw_resp_bits_s1_entry_v».getLsbD 0
  let n384 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 0
  let n385 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 1
  let n386 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 2
  let n387 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 3
  let n388 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 4
  let n389 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 5
  let n390 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 6
  let n391 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 7
  let n392 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 8
  let n393 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 9
  let n394 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 10
  let n395 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 11
  let n396 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 12
  let n397 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 13
  let n495 := input.«io_ptw_resp_bits_s1_pf».getLsbD 0
  let n455 := input.«io_ptw_resp_bits_s1_ppn_low_0».getLsbD 0
  let n456 := input.«io_ptw_resp_bits_s1_ppn_low_0».getLsbD 1
  let n457 := input.«io_ptw_resp_bits_s1_ppn_low_0».getLsbD 2
  let n458 := input.«io_ptw_resp_bits_s1_ppn_low_1».getLsbD 0
  let n459 := input.«io_ptw_resp_bits_s1_ppn_low_1».getLsbD 1
  let n460 := input.«io_ptw_resp_bits_s1_ppn_low_1».getLsbD 2
  let n461 := input.«io_ptw_resp_bits_s1_ppn_low_2».getLsbD 0
  let n462 := input.«io_ptw_resp_bits_s1_ppn_low_2».getLsbD 1
  let n463 := input.«io_ptw_resp_bits_s1_ppn_low_2».getLsbD 2
  let n464 := input.«io_ptw_resp_bits_s1_ppn_low_3».getLsbD 0
  let n465 := input.«io_ptw_resp_bits_s1_ppn_low_3».getLsbD 1
  let n466 := input.«io_ptw_resp_bits_s1_ppn_low_3».getLsbD 2
  let n467 := input.«io_ptw_resp_bits_s1_ppn_low_4».getLsbD 0
  let n468 := input.«io_ptw_resp_bits_s1_ppn_low_4».getLsbD 1
  let n469 := input.«io_ptw_resp_bits_s1_ppn_low_4».getLsbD 2
  let n470 := input.«io_ptw_resp_bits_s1_ppn_low_5».getLsbD 0
  let n471 := input.«io_ptw_resp_bits_s1_ppn_low_5».getLsbD 1
  let n472 := input.«io_ptw_resp_bits_s1_ppn_low_5».getLsbD 2
  let n473 := input.«io_ptw_resp_bits_s1_ppn_low_6».getLsbD 0
  let n474 := input.«io_ptw_resp_bits_s1_ppn_low_6».getLsbD 1
  let n475 := input.«io_ptw_resp_bits_s1_ppn_low_6».getLsbD 2
  let n476 := input.«io_ptw_resp_bits_s1_ppn_low_7».getLsbD 0
  let n477 := input.«io_ptw_resp_bits_s1_ppn_low_7».getLsbD 1
  let n478 := input.«io_ptw_resp_bits_s1_ppn_low_7».getLsbD 2
  let n487 := input.«io_ptw_resp_bits_s1_pteidx_0».getLsbD 0
  let n488 := input.«io_ptw_resp_bits_s1_pteidx_1».getLsbD 0
  let n489 := input.«io_ptw_resp_bits_s1_pteidx_2».getLsbD 0
  let n490 := input.«io_ptw_resp_bits_s1_pteidx_3».getLsbD 0
  let n491 := input.«io_ptw_resp_bits_s1_pteidx_4».getLsbD 0
  let n492 := input.«io_ptw_resp_bits_s1_pteidx_5».getLsbD 0
  let n493 := input.«io_ptw_resp_bits_s1_pteidx_6».getLsbD 0
  let n494 := input.«io_ptw_resp_bits_s1_pteidx_7».getLsbD 0
  let n479 := input.«io_ptw_resp_bits_s1_valididx_0».getLsbD 0
  let n480 := input.«io_ptw_resp_bits_s1_valididx_1».getLsbD 0
  let n481 := input.«io_ptw_resp_bits_s1_valididx_2».getLsbD 0
  let n482 := input.«io_ptw_resp_bits_s1_valididx_3».getLsbD 0
  let n483 := input.«io_ptw_resp_bits_s1_valididx_4».getLsbD 0
  let n484 := input.«io_ptw_resp_bits_s1_valididx_5».getLsbD 0
  let n485 := input.«io_ptw_resp_bits_s1_valididx_6».getLsbD 0
  let n486 := input.«io_ptw_resp_bits_s1_valididx_7».getLsbD 0
  let n595 := input.«io_ptw_resp_bits_s2_entry_level».getLsbD 0
  let n596 := input.«io_ptw_resp_bits_s2_entry_level».getLsbD 1
  let n549 := input.«io_ptw_resp_bits_s2_entry_n».getLsbD 0
  let n550 := input.«io_ptw_resp_bits_s2_entry_pbmt».getLsbD 0
  let n551 := input.«io_ptw_resp_bits_s2_entry_pbmt».getLsbD 1
  let n591 := input.«io_ptw_resp_bits_s2_entry_perm_a».getLsbD 0
  let n590 := input.«io_ptw_resp_bits_s2_entry_perm_d».getLsbD 0
  let n594 := input.«io_ptw_resp_bits_s2_entry_perm_r».getLsbD 0
  let n593 := input.«io_ptw_resp_bits_s2_entry_perm_w».getLsbD 0
  let n592 := input.«io_ptw_resp_bits_s2_entry_perm_x».getLsbD 0
  let n552 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 0
  let n553 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 1
  let n554 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 2
  let n555 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 3
  let n556 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 4
  let n557 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 5
  let n558 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 6
  let n559 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 7
  let n560 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 8
  let n561 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 9
  let n562 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 10
  let n563 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 11
  let n564 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 12
  let n565 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 13
  let n566 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 14
  let n567 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 15
  let n568 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 16
  let n569 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 17
  let n570 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 18
  let n571 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 19
  let n572 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 20
  let n573 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 21
  let n574 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 22
  let n575 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 23
  let n576 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 24
  let n577 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 25
  let n578 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 26
  let n579 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 27
  let n580 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 28
  let n581 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 29
  let n582 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 30
  let n583 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 31
  let n584 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 32
  let n585 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 33
  let n586 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 34
  let n587 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 35
  let n588 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 36
  let n589 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 37
  let n497 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 0
  let n498 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 1
  let n499 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 2
  let n500 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 3
  let n501 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 4
  let n502 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 5
  let n503 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 6
  let n504 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 7
  let n505 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 8
  let n506 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 9
  let n507 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 10
  let n508 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 11
  let n509 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 12
  let n510 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 13
  let n511 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 14
  let n512 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 15
  let n513 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 16
  let n514 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 17
  let n515 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 18
  let n516 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 19
  let n517 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 20
  let n518 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 21
  let n519 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 22
  let n520 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 23
  let n521 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 24
  let n522 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 25
  let n523 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 26
  let n524 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 27
  let n525 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 28
  let n526 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 29
  let n527 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 30
  let n528 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 31
  let n529 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 32
  let n530 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 33
  let n531 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 34
  let n532 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 35
  let n533 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 36
  let n534 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 37
  let n535 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 0
  let n536 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 1
  let n537 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 2
  let n538 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 3
  let n539 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 4
  let n540 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 5
  let n541 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 6
  let n542 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 7
  let n543 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 8
  let n544 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 9
  let n545 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 10
  let n546 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 11
  let n547 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 12
  let n548 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 13
  let n598 := input.«io_ptw_resp_bits_s2_gaf».getLsbD 0
  let n597 := input.«io_ptw_resp_bits_s2_gpf».getLsbD 0
  let n331 := input.«io_ptw_resp_bits_s2xlate».getLsbD 0
  let n332 := input.«io_ptw_resp_bits_s2xlate».getLsbD 1
  let n330 := input.«io_ptw_resp_valid».getLsbD 0
  let n319 := input.«io_redirect_bits_level».getLsbD 0
  let n320 := input.«io_redirect_bits_robIdx_flag».getLsbD 0
  let n329 := input.«io_redirect_bits_robIdx_isFormer».getLsbD 0
  let n321 := input.«io_redirect_bits_robIdx_value».getLsbD 0
  let n322 := input.«io_redirect_bits_robIdx_value».getLsbD 1
  let n323 := input.«io_redirect_bits_robIdx_value».getLsbD 2
  let n324 := input.«io_redirect_bits_robIdx_value».getLsbD 3
  let n325 := input.«io_redirect_bits_robIdx_value».getLsbD 4
  let n326 := input.«io_redirect_bits_robIdx_value».getLsbD 5
  let n327 := input.«io_redirect_bits_robIdx_value».getLsbD 6
  let n328 := input.«io_redirect_bits_robIdx_value».getLsbD 7
  let n318 := input.«io_redirect_valid».getLsbD 0
  let n213 := input.«io_requestor_0_req_bits_isPrefetch».getLsbD 0
  let n163 := input.«io_requestor_0_req_bits_vaddr».getLsbD 0
  let n164 := input.«io_requestor_0_req_bits_vaddr».getLsbD 1
  let n165 := input.«io_requestor_0_req_bits_vaddr».getLsbD 2
  let n166 := input.«io_requestor_0_req_bits_vaddr».getLsbD 3
  let n167 := input.«io_requestor_0_req_bits_vaddr».getLsbD 4
  let n168 := input.«io_requestor_0_req_bits_vaddr».getLsbD 5
  let n169 := input.«io_requestor_0_req_bits_vaddr».getLsbD 6
  let n170 := input.«io_requestor_0_req_bits_vaddr».getLsbD 7
  let n171 := input.«io_requestor_0_req_bits_vaddr».getLsbD 8
  let n172 := input.«io_requestor_0_req_bits_vaddr».getLsbD 9
  let n173 := input.«io_requestor_0_req_bits_vaddr».getLsbD 10
  let n174 := input.«io_requestor_0_req_bits_vaddr».getLsbD 11
  let n175 := input.«io_requestor_0_req_bits_vaddr».getLsbD 12
  let n176 := input.«io_requestor_0_req_bits_vaddr».getLsbD 13
  let n177 := input.«io_requestor_0_req_bits_vaddr».getLsbD 14
  let n178 := input.«io_requestor_0_req_bits_vaddr».getLsbD 15
  let n179 := input.«io_requestor_0_req_bits_vaddr».getLsbD 16
  let n180 := input.«io_requestor_0_req_bits_vaddr».getLsbD 17
  let n181 := input.«io_requestor_0_req_bits_vaddr».getLsbD 18
  let n182 := input.«io_requestor_0_req_bits_vaddr».getLsbD 19
  let n183 := input.«io_requestor_0_req_bits_vaddr».getLsbD 20
  let n184 := input.«io_requestor_0_req_bits_vaddr».getLsbD 21
  let n185 := input.«io_requestor_0_req_bits_vaddr».getLsbD 22
  let n186 := input.«io_requestor_0_req_bits_vaddr».getLsbD 23
  let n187 := input.«io_requestor_0_req_bits_vaddr».getLsbD 24
  let n188 := input.«io_requestor_0_req_bits_vaddr».getLsbD 25
  let n189 := input.«io_requestor_0_req_bits_vaddr».getLsbD 26
  let n190 := input.«io_requestor_0_req_bits_vaddr».getLsbD 27
  let n191 := input.«io_requestor_0_req_bits_vaddr».getLsbD 28
  let n192 := input.«io_requestor_0_req_bits_vaddr».getLsbD 29
  let n193 := input.«io_requestor_0_req_bits_vaddr».getLsbD 30
  let n194 := input.«io_requestor_0_req_bits_vaddr».getLsbD 31
  let n195 := input.«io_requestor_0_req_bits_vaddr».getLsbD 32
  let n196 := input.«io_requestor_0_req_bits_vaddr».getLsbD 33
  let n197 := input.«io_requestor_0_req_bits_vaddr».getLsbD 34
  let n198 := input.«io_requestor_0_req_bits_vaddr».getLsbD 35
  let n199 := input.«io_requestor_0_req_bits_vaddr».getLsbD 36
  let n200 := input.«io_requestor_0_req_bits_vaddr».getLsbD 37
  let n201 := input.«io_requestor_0_req_bits_vaddr».getLsbD 38
  let n202 := input.«io_requestor_0_req_bits_vaddr».getLsbD 39
  let n203 := input.«io_requestor_0_req_bits_vaddr».getLsbD 40
  let n204 := input.«io_requestor_0_req_bits_vaddr».getLsbD 41
  let n205 := input.«io_requestor_0_req_bits_vaddr».getLsbD 42
  let n206 := input.«io_requestor_0_req_bits_vaddr».getLsbD 43
  let n207 := input.«io_requestor_0_req_bits_vaddr».getLsbD 44
  let n208 := input.«io_requestor_0_req_bits_vaddr».getLsbD 45
  let n209 := input.«io_requestor_0_req_bits_vaddr».getLsbD 46
  let n210 := input.«io_requestor_0_req_bits_vaddr».getLsbD 47
  let n211 := input.«io_requestor_0_req_bits_vaddr».getLsbD 48
  let n212 := input.«io_requestor_0_req_bits_vaddr».getLsbD 49
  let n162 := input.«io_requestor_0_req_valid».getLsbD 0
  let n265 := input.«io_requestor_1_req_bits_isPrefetch».getLsbD 0
  let n215 := input.«io_requestor_1_req_bits_vaddr».getLsbD 0
  let n216 := input.«io_requestor_1_req_bits_vaddr».getLsbD 1
  let n217 := input.«io_requestor_1_req_bits_vaddr».getLsbD 2
  let n218 := input.«io_requestor_1_req_bits_vaddr».getLsbD 3
  let n219 := input.«io_requestor_1_req_bits_vaddr».getLsbD 4
  let n220 := input.«io_requestor_1_req_bits_vaddr».getLsbD 5
  let n221 := input.«io_requestor_1_req_bits_vaddr».getLsbD 6
  let n222 := input.«io_requestor_1_req_bits_vaddr».getLsbD 7
  let n223 := input.«io_requestor_1_req_bits_vaddr».getLsbD 8
  let n224 := input.«io_requestor_1_req_bits_vaddr».getLsbD 9
  let n225 := input.«io_requestor_1_req_bits_vaddr».getLsbD 10
  let n226 := input.«io_requestor_1_req_bits_vaddr».getLsbD 11
  let n227 := input.«io_requestor_1_req_bits_vaddr».getLsbD 12
  let n228 := input.«io_requestor_1_req_bits_vaddr».getLsbD 13
  let n229 := input.«io_requestor_1_req_bits_vaddr».getLsbD 14
  let n230 := input.«io_requestor_1_req_bits_vaddr».getLsbD 15
  let n231 := input.«io_requestor_1_req_bits_vaddr».getLsbD 16
  let n232 := input.«io_requestor_1_req_bits_vaddr».getLsbD 17
  let n233 := input.«io_requestor_1_req_bits_vaddr».getLsbD 18
  let n234 := input.«io_requestor_1_req_bits_vaddr».getLsbD 19
  let n235 := input.«io_requestor_1_req_bits_vaddr».getLsbD 20
  let n236 := input.«io_requestor_1_req_bits_vaddr».getLsbD 21
  let n237 := input.«io_requestor_1_req_bits_vaddr».getLsbD 22
  let n238 := input.«io_requestor_1_req_bits_vaddr».getLsbD 23
  let n239 := input.«io_requestor_1_req_bits_vaddr».getLsbD 24
  let n240 := input.«io_requestor_1_req_bits_vaddr».getLsbD 25
  let n241 := input.«io_requestor_1_req_bits_vaddr».getLsbD 26
  let n242 := input.«io_requestor_1_req_bits_vaddr».getLsbD 27
  let n243 := input.«io_requestor_1_req_bits_vaddr».getLsbD 28
  let n244 := input.«io_requestor_1_req_bits_vaddr».getLsbD 29
  let n245 := input.«io_requestor_1_req_bits_vaddr».getLsbD 30
  let n246 := input.«io_requestor_1_req_bits_vaddr».getLsbD 31
  let n247 := input.«io_requestor_1_req_bits_vaddr».getLsbD 32
  let n248 := input.«io_requestor_1_req_bits_vaddr».getLsbD 33
  let n249 := input.«io_requestor_1_req_bits_vaddr».getLsbD 34
  let n250 := input.«io_requestor_1_req_bits_vaddr».getLsbD 35
  let n251 := input.«io_requestor_1_req_bits_vaddr».getLsbD 36
  let n252 := input.«io_requestor_1_req_bits_vaddr».getLsbD 37
  let n253 := input.«io_requestor_1_req_bits_vaddr».getLsbD 38
  let n254 := input.«io_requestor_1_req_bits_vaddr».getLsbD 39
  let n255 := input.«io_requestor_1_req_bits_vaddr».getLsbD 40
  let n256 := input.«io_requestor_1_req_bits_vaddr».getLsbD 41
  let n257 := input.«io_requestor_1_req_bits_vaddr».getLsbD 42
  let n258 := input.«io_requestor_1_req_bits_vaddr».getLsbD 43
  let n259 := input.«io_requestor_1_req_bits_vaddr».getLsbD 44
  let n260 := input.«io_requestor_1_req_bits_vaddr».getLsbD 45
  let n261 := input.«io_requestor_1_req_bits_vaddr».getLsbD 46
  let n262 := input.«io_requestor_1_req_bits_vaddr».getLsbD 47
  let n263 := input.«io_requestor_1_req_bits_vaddr».getLsbD 48
  let n264 := input.«io_requestor_1_req_bits_vaddr».getLsbD 49
  let n214 := input.«io_requestor_1_req_valid».getLsbD 0
  let n317 := input.«io_requestor_2_req_bits_isPrefetch».getLsbD 0
  let n267 := input.«io_requestor_2_req_bits_vaddr».getLsbD 0
  let n268 := input.«io_requestor_2_req_bits_vaddr».getLsbD 1
  let n269 := input.«io_requestor_2_req_bits_vaddr».getLsbD 2
  let n270 := input.«io_requestor_2_req_bits_vaddr».getLsbD 3
  let n271 := input.«io_requestor_2_req_bits_vaddr».getLsbD 4
  let n272 := input.«io_requestor_2_req_bits_vaddr».getLsbD 5
  let n273 := input.«io_requestor_2_req_bits_vaddr».getLsbD 6
  let n274 := input.«io_requestor_2_req_bits_vaddr».getLsbD 7
  let n275 := input.«io_requestor_2_req_bits_vaddr».getLsbD 8
  let n276 := input.«io_requestor_2_req_bits_vaddr».getLsbD 9
  let n277 := input.«io_requestor_2_req_bits_vaddr».getLsbD 10
  let n278 := input.«io_requestor_2_req_bits_vaddr».getLsbD 11
  let n279 := input.«io_requestor_2_req_bits_vaddr».getLsbD 12
  let n280 := input.«io_requestor_2_req_bits_vaddr».getLsbD 13
  let n281 := input.«io_requestor_2_req_bits_vaddr».getLsbD 14
  let n282 := input.«io_requestor_2_req_bits_vaddr».getLsbD 15
  let n283 := input.«io_requestor_2_req_bits_vaddr».getLsbD 16
  let n284 := input.«io_requestor_2_req_bits_vaddr».getLsbD 17
  let n285 := input.«io_requestor_2_req_bits_vaddr».getLsbD 18
  let n286 := input.«io_requestor_2_req_bits_vaddr».getLsbD 19
  let n287 := input.«io_requestor_2_req_bits_vaddr».getLsbD 20
  let n288 := input.«io_requestor_2_req_bits_vaddr».getLsbD 21
  let n289 := input.«io_requestor_2_req_bits_vaddr».getLsbD 22
  let n290 := input.«io_requestor_2_req_bits_vaddr».getLsbD 23
  let n291 := input.«io_requestor_2_req_bits_vaddr».getLsbD 24
  let n292 := input.«io_requestor_2_req_bits_vaddr».getLsbD 25
  let n293 := input.«io_requestor_2_req_bits_vaddr».getLsbD 26
  let n294 := input.«io_requestor_2_req_bits_vaddr».getLsbD 27
  let n295 := input.«io_requestor_2_req_bits_vaddr».getLsbD 28
  let n296 := input.«io_requestor_2_req_bits_vaddr».getLsbD 29
  let n297 := input.«io_requestor_2_req_bits_vaddr».getLsbD 30
  let n298 := input.«io_requestor_2_req_bits_vaddr».getLsbD 31
  let n299 := input.«io_requestor_2_req_bits_vaddr».getLsbD 32
  let n300 := input.«io_requestor_2_req_bits_vaddr».getLsbD 33
  let n301 := input.«io_requestor_2_req_bits_vaddr».getLsbD 34
  let n302 := input.«io_requestor_2_req_bits_vaddr».getLsbD 35
  let n303 := input.«io_requestor_2_req_bits_vaddr».getLsbD 36
  let n304 := input.«io_requestor_2_req_bits_vaddr».getLsbD 37
  let n305 := input.«io_requestor_2_req_bits_vaddr».getLsbD 38
  let n306 := input.«io_requestor_2_req_bits_vaddr».getLsbD 39
  let n307 := input.«io_requestor_2_req_bits_vaddr».getLsbD 40
  let n308 := input.«io_requestor_2_req_bits_vaddr».getLsbD 41
  let n309 := input.«io_requestor_2_req_bits_vaddr».getLsbD 42
  let n310 := input.«io_requestor_2_req_bits_vaddr».getLsbD 43
  let n311 := input.«io_requestor_2_req_bits_vaddr».getLsbD 44
  let n312 := input.«io_requestor_2_req_bits_vaddr».getLsbD 45
  let n313 := input.«io_requestor_2_req_bits_vaddr».getLsbD 46
  let n314 := input.«io_requestor_2_req_bits_vaddr».getLsbD 47
  let n315 := input.«io_requestor_2_req_bits_vaddr».getLsbD 48
  let n316 := input.«io_requestor_2_req_bits_vaddr».getLsbD 49
  let n266 := input.«io_requestor_2_req_valid».getLsbD 0
  let n600 := input.«io_robPendingPtr_flag».getLsbD 0
  let n609 := input.«io_robPendingPtr_isFormer».getLsbD 0
  let n601 := input.«io_robPendingPtr_value».getLsbD 0
  let n602 := input.«io_robPendingPtr_value».getLsbD 1
  let n603 := input.«io_robPendingPtr_value».getLsbD 2
  let n604 := input.«io_robPendingPtr_value».getLsbD 3
  let n605 := input.«io_robPendingPtr_value».getLsbD 4
  let n606 := input.«io_robPendingPtr_value».getLsbD 5
  let n607 := input.«io_robPendingPtr_value».getLsbD 6
  let n608 := input.«io_robPendingPtr_value».getLsbD 7
  let n7 := input.«io_sfence_bits_addr».getLsbD 0
  let n8 := input.«io_sfence_bits_addr».getLsbD 1
  let n9 := input.«io_sfence_bits_addr».getLsbD 2
  let n10 := input.«io_sfence_bits_addr».getLsbD 3
  let n11 := input.«io_sfence_bits_addr».getLsbD 4
  let n12 := input.«io_sfence_bits_addr».getLsbD 5
  let n13 := input.«io_sfence_bits_addr».getLsbD 6
  let n14 := input.«io_sfence_bits_addr».getLsbD 7
  let n15 := input.«io_sfence_bits_addr».getLsbD 8
  let n16 := input.«io_sfence_bits_addr».getLsbD 9
  let n17 := input.«io_sfence_bits_addr».getLsbD 10
  let n18 := input.«io_sfence_bits_addr».getLsbD 11
  let n19 := input.«io_sfence_bits_addr».getLsbD 12
  let n20 := input.«io_sfence_bits_addr».getLsbD 13
  let n21 := input.«io_sfence_bits_addr».getLsbD 14
  let n22 := input.«io_sfence_bits_addr».getLsbD 15
  let n23 := input.«io_sfence_bits_addr».getLsbD 16
  let n24 := input.«io_sfence_bits_addr».getLsbD 17
  let n25 := input.«io_sfence_bits_addr».getLsbD 18
  let n26 := input.«io_sfence_bits_addr».getLsbD 19
  let n27 := input.«io_sfence_bits_addr».getLsbD 20
  let n28 := input.«io_sfence_bits_addr».getLsbD 21
  let n29 := input.«io_sfence_bits_addr».getLsbD 22
  let n30 := input.«io_sfence_bits_addr».getLsbD 23
  let n31 := input.«io_sfence_bits_addr».getLsbD 24
  let n32 := input.«io_sfence_bits_addr».getLsbD 25
  let n33 := input.«io_sfence_bits_addr».getLsbD 26
  let n34 := input.«io_sfence_bits_addr».getLsbD 27
  let n35 := input.«io_sfence_bits_addr».getLsbD 28
  let n36 := input.«io_sfence_bits_addr».getLsbD 29
  let n37 := input.«io_sfence_bits_addr».getLsbD 30
  let n38 := input.«io_sfence_bits_addr».getLsbD 31
  let n39 := input.«io_sfence_bits_addr».getLsbD 32
  let n40 := input.«io_sfence_bits_addr».getLsbD 33
  let n41 := input.«io_sfence_bits_addr».getLsbD 34
  let n42 := input.«io_sfence_bits_addr».getLsbD 35
  let n43 := input.«io_sfence_bits_addr».getLsbD 36
  let n44 := input.«io_sfence_bits_addr».getLsbD 37
  let n45 := input.«io_sfence_bits_addr».getLsbD 38
  let n46 := input.«io_sfence_bits_addr».getLsbD 39
  let n47 := input.«io_sfence_bits_addr».getLsbD 40
  let n48 := input.«io_sfence_bits_addr».getLsbD 41
  let n49 := input.«io_sfence_bits_addr».getLsbD 42
  let n50 := input.«io_sfence_bits_addr».getLsbD 43
  let n51 := input.«io_sfence_bits_addr».getLsbD 44
  let n52 := input.«io_sfence_bits_addr».getLsbD 45
  let n53 := input.«io_sfence_bits_addr».getLsbD 46
  let n54 := input.«io_sfence_bits_addr».getLsbD 47
  let n55 := input.«io_sfence_bits_addr».getLsbD 48
  let n56 := input.«io_sfence_bits_addr».getLsbD 49
  let n74 := input.«io_sfence_bits_hg».getLsbD 0
  let n73 := input.«io_sfence_bits_hv».getLsbD 0
  let n57 := input.«io_sfence_bits_id».getLsbD 0
  let n58 := input.«io_sfence_bits_id».getLsbD 1
  let n59 := input.«io_sfence_bits_id».getLsbD 2
  let n60 := input.«io_sfence_bits_id».getLsbD 3
  let n61 := input.«io_sfence_bits_id».getLsbD 4
  let n62 := input.«io_sfence_bits_id».getLsbD 5
  let n63 := input.«io_sfence_bits_id».getLsbD 6
  let n64 := input.«io_sfence_bits_id».getLsbD 7
  let n65 := input.«io_sfence_bits_id».getLsbD 8
  let n66 := input.«io_sfence_bits_id».getLsbD 9
  let n67 := input.«io_sfence_bits_id».getLsbD 10
  let n68 := input.«io_sfence_bits_id».getLsbD 11
  let n69 := input.«io_sfence_bits_id».getLsbD 12
  let n70 := input.«io_sfence_bits_id».getLsbD 13
  let n71 := input.«io_sfence_bits_id».getLsbD 14
  let n72 := input.«io_sfence_bits_id».getLsbD 15
  let n5 := input.«io_sfence_bits_rs1».getLsbD 0
  let n6 := input.«io_sfence_bits_rs2».getLsbD 0
  let n4 := input.«io_sfence_valid».getLsbD 0
  let n3 := input.«reset».getLsbD 0
  let n610 := state.regs.getLsbD 0
  let n611 := state.regs.getLsbD 1
  let n612 := state.regs.getLsbD 2
  let n613 := state.regs.getLsbD 3
  let n614 := state.regs.getLsbD 4
  let n615 := state.regs.getLsbD 5
  let n616 := state.regs.getLsbD 6
  let n617 := state.regs.getLsbD 7
  let n618 := state.regs.getLsbD 8
  let n619 := state.regs.getLsbD 9
  let n620 := state.regs.getLsbD 10
  let n621 := state.regs.getLsbD 11
  let n622 := state.regs.getLsbD 12
  let n623 := state.regs.getLsbD 13
  let n624 := state.regs.getLsbD 14
  let n625 := state.regs.getLsbD 15
  let n626 := state.regs.getLsbD 16
  let n627 := state.regs.getLsbD 17
  let n628 := state.regs.getLsbD 18
  let n629 := state.regs.getLsbD 19
  let n630 := state.regs.getLsbD 20
  let n631 := state.regs.getLsbD 21
  let n632 := state.regs.getLsbD 22
  let n1696 := state.regs.getLsbD 23
  let n1698 := state.regs.getLsbD 24
  let n1700 := state.regs.getLsbD 25
  let n633 := if n3 then false else n1696
  let n634 := if n3 then false else n1698
  let n635 := if n3 then false else n1700
  let n636 := n630 != n623
  let n637 := n632 != n625
  let n742 := !n628
  let n745 := !n627
  let n749 := n627 && n626
  let n1697 := if n3 then false else n266
  let n1699 := if n3 then false else n214
  let n1701 := if n3 then false else n162
  let n640 := n633 != n621
  let n639 := n634 != n620
  let n638 := n635 != n619
  let n737 := n635 || n634
  let n734 := n636 || n637
  let n752 := n745 || n3
  let n743 := n3 || n749
  let n735 := n638 || n639
  let n738 := n737 || n633
  let n739 := !n734
  let n750 := n752 || n626
  let n744 := !n743
  let n736 := n735 || n640
  let n740 := !n738
  let n753 := n739 && n739
  let n741 := !n736
  let n748 := n744 || n740
  let n746 := n753 && n739
  let n751 := n750 || n741
  let n747 := n742 || n746
  let ev_p0_goal_latency := if true && !n751 then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_clear := if true && !n748 then RTL2Lean.Event.failed else .quiet
  let ev_p2_goal_mirror := if true && !n747 then RTL2Lean.Event.failed else .quiet
  let next : State := { regs := if clockEdge then BitVec.ofNat _ (RTL2Lean.pack [n279, n280, n281, n227, n228, n229, n175, n176, n177, n162, n214, n266, n150, n622, n151, n624, n3, true, n627, n150, n629, n151, n631, n1697, n1699, n1701]) else BitVec.ofNat _ (RTL2Lean.pack [n610, n611, n612, n613, n614, n615, n616, n617, n618, n619, n620, n621, n622, n623, n624, n625, n626, n627, n628, n629, n630, n631, n632, n633, n634, n635]) }
  (next, ⟨{  }, #[ev_p0_goal_latency, ev_p1_goal_clear, ev_p2_goal_mirror], #[true, true, true]⟩)

def settle (state : State) (input : Inputs) : State × Outputs :=
  let (next, frame) := evaluate false state input
  (next, frame.outputs)

def step (state : State) (input : Inputs) : State × Frame :=
  evaluate true state input

def runPrefix (state : State) : List Inputs → List Frame
  | [] => []
  | input :: tail =>
    let (next, frame) := step state input
    frame :: runPrefix next tail

def stateAt (state : State) (inputs : Nat → Inputs) : Nat → State
  | 0 => state
  | n + 1 => (step (stateAt state inputs n) (inputs n)).1

def frameAt (state : State) (inputs : Nat → Inputs) (n : Nat) : Frame :=
  (step (stateAt state inputs n) (inputs n)).2

def assumes (frame : Frame) : Bool :=
  let _ := frame; true

def admissible (state : State) (inputs : Nat → Inputs) : Prop :=
  init state ∧ (∀ n, assumes (frameAt state inputs n) = true)

def admissibleThrough (state : State) (inputs : Nat → Inputs) (cycle : Nat) : Prop :=
  ∀ n ≤ cycle, assumes (frameAt state inputs n) = true

def p0_goal_latency_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_latency_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_latency_holds f
def p0_goal_latency_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_latency_holds (frameAt s inputs n)

def p1_goal_clear_holds (frame : Frame) : Prop := frame.events[1]! ≠ .failed
def p1_goal_clear_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p1_goal_clear_holds f
def p1_goal_clear_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p1_goal_clear_holds (frameAt s inputs n)

def p2_goal_mirror_holds (frame : Frame) : Prop := frame.events[2]! ≠ .failed
def p2_goal_mirror_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p2_goal_mirror_holds f
def p2_goal_mirror_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p2_goal_mirror_holds (frameAt s inputs n)

end Model
