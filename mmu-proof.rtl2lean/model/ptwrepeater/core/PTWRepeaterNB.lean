import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «io_csr_hgatp_changed» : BitVec 1
  «io_csr_priv_virt_changed» : BitVec 1
  «io_csr_satp_changed» : BitVec 1
  «io_csr_vsatp_changed» : BitVec 1
  «io_ptw_req_0_ready» : BitVec 1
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
  «io_sfence_valid» : BitVec 1
  «io_tlb_req_0_bits_s2xlate» : BitVec 2
  «io_tlb_req_0_bits_vpn» : BitVec 38
  «io_tlb_req_0_valid» : BitVec 1
  «io_tlb_resp_ready» : BitVec 1
  «reset» : BitVec 1
  deriving Repr, Inhabited

structure Outputs where
  «io_ptw_req_0_bits_s2xlate» : BitVec 2
  «io_ptw_req_0_bits_vpn» : BitVec 38
  «io_ptw_req_0_valid» : BitVec 1
  «io_ptw_resp_ready» : BitVec 1
  «io_tlb_req_0_ready» : BitVec 1
  «io_tlb_resp_bits_s1_addr_low» : BitVec 3
  «io_tlb_resp_bits_s1_af» : BitVec 1
  «io_tlb_resp_bits_s1_entry_asid» : BitVec 16
  «io_tlb_resp_bits_s1_entry_level» : BitVec 2
  «io_tlb_resp_bits_s1_entry_n» : BitVec 1
  «io_tlb_resp_bits_s1_entry_pbmt» : BitVec 2
  «io_tlb_resp_bits_s1_entry_perm_a» : BitVec 1
  «io_tlb_resp_bits_s1_entry_perm_d» : BitVec 1
  «io_tlb_resp_bits_s1_entry_perm_g» : BitVec 1
  «io_tlb_resp_bits_s1_entry_perm_r» : BitVec 1
  «io_tlb_resp_bits_s1_entry_perm_u» : BitVec 1
  «io_tlb_resp_bits_s1_entry_perm_w» : BitVec 1
  «io_tlb_resp_bits_s1_entry_perm_x» : BitVec 1
  «io_tlb_resp_bits_s1_entry_ppn» : BitVec 41
  «io_tlb_resp_bits_s1_entry_tag» : BitVec 35
  «io_tlb_resp_bits_s1_entry_v» : BitVec 1
  «io_tlb_resp_bits_s1_entry_vmid» : BitVec 14
  «io_tlb_resp_bits_s1_pf» : BitVec 1
  «io_tlb_resp_bits_s1_ppn_low_0» : BitVec 3
  «io_tlb_resp_bits_s1_ppn_low_1» : BitVec 3
  «io_tlb_resp_bits_s1_ppn_low_2» : BitVec 3
  «io_tlb_resp_bits_s1_ppn_low_3» : BitVec 3
  «io_tlb_resp_bits_s1_ppn_low_4» : BitVec 3
  «io_tlb_resp_bits_s1_ppn_low_5» : BitVec 3
  «io_tlb_resp_bits_s1_ppn_low_6» : BitVec 3
  «io_tlb_resp_bits_s1_ppn_low_7» : BitVec 3
  «io_tlb_resp_bits_s1_pteidx_0» : BitVec 1
  «io_tlb_resp_bits_s1_pteidx_1» : BitVec 1
  «io_tlb_resp_bits_s1_pteidx_2» : BitVec 1
  «io_tlb_resp_bits_s1_pteidx_3» : BitVec 1
  «io_tlb_resp_bits_s1_pteidx_4» : BitVec 1
  «io_tlb_resp_bits_s1_pteidx_5» : BitVec 1
  «io_tlb_resp_bits_s1_pteidx_6» : BitVec 1
  «io_tlb_resp_bits_s1_pteidx_7» : BitVec 1
  «io_tlb_resp_bits_s1_valididx_0» : BitVec 1
  «io_tlb_resp_bits_s1_valididx_1» : BitVec 1
  «io_tlb_resp_bits_s1_valididx_2» : BitVec 1
  «io_tlb_resp_bits_s1_valididx_3» : BitVec 1
  «io_tlb_resp_bits_s1_valididx_4» : BitVec 1
  «io_tlb_resp_bits_s1_valididx_5» : BitVec 1
  «io_tlb_resp_bits_s1_valididx_6» : BitVec 1
  «io_tlb_resp_bits_s1_valididx_7» : BitVec 1
  «io_tlb_resp_bits_s2_entry_level» : BitVec 2
  «io_tlb_resp_bits_s2_entry_n» : BitVec 1
  «io_tlb_resp_bits_s2_entry_pbmt» : BitVec 2
  «io_tlb_resp_bits_s2_entry_perm_a» : BitVec 1
  «io_tlb_resp_bits_s2_entry_perm_d» : BitVec 1
  «io_tlb_resp_bits_s2_entry_perm_r» : BitVec 1
  «io_tlb_resp_bits_s2_entry_perm_w» : BitVec 1
  «io_tlb_resp_bits_s2_entry_perm_x» : BitVec 1
  «io_tlb_resp_bits_s2_entry_ppn» : BitVec 38
  «io_tlb_resp_bits_s2_entry_tag» : BitVec 38
  «io_tlb_resp_bits_s2_entry_vmid» : BitVec 14
  «io_tlb_resp_bits_s2_gaf» : BitVec 1
  «io_tlb_resp_bits_s2_gpf» : BitVec 1
  «io_tlb_resp_bits_s2xlate» : BitVec 2
  «io_tlb_resp_valid» : BitVec 1
  deriving Repr, Inhabited

structure State where
  regs : BitVec 312

structure Frame where
  outputs : Outputs
  events : Array RTL2Lean.Event
  enabledAssertions : Array Bool
  deriving Repr, Inhabited

def initialState (unconstrained : BitVec 312 := 0) : State :=
  { regs := unconstrained }

def init (state : State) : Prop :=
  True

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
private def evaluate (clockEdge : Bool) (state : State) (input : Inputs) : State × Frame :=
  let n7 := input.«io_csr_hgatp_changed».getLsbD 0
  let n8 := input.«io_csr_priv_virt_changed».getLsbD 0
  let n5 := input.«io_csr_satp_changed».getLsbD 0
  let n6 := input.«io_csr_vsatp_changed».getLsbD 0
  let n321 := input.«io_ptw_req_0_ready».getLsbD 0
  let n486 := input.«io_ptw_resp_bits_s1_addr_low».getLsbD 0
  let n487 := input.«io_ptw_resp_bits_s1_addr_low».getLsbD 1
  let n488 := input.«io_ptw_resp_bits_s1_addr_low».getLsbD 2
  let n530 := input.«io_ptw_resp_bits_s1_af».getLsbD 0
  let n402 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 0
  let n403 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 1
  let n404 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 2
  let n405 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 3
  let n406 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 4
  let n407 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 5
  let n408 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 6
  let n409 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 7
  let n410 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 8
  let n411 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 9
  let n412 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 10
  let n413 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 11
  let n414 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 12
  let n415 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 13
  let n416 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 14
  let n417 := input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 15
  let n442 := input.«io_ptw_resp_bits_s1_entry_level».getLsbD 0
  let n443 := input.«io_ptw_resp_bits_s1_entry_level».getLsbD 1
  let n432 := input.«io_ptw_resp_bits_s1_entry_n».getLsbD 0
  let n433 := input.«io_ptw_resp_bits_s1_entry_pbmt».getLsbD 0
  let n434 := input.«io_ptw_resp_bits_s1_entry_pbmt».getLsbD 1
  let n436 := input.«io_ptw_resp_bits_s1_entry_perm_a».getLsbD 0
  let n435 := input.«io_ptw_resp_bits_s1_entry_perm_d».getLsbD 0
  let n437 := input.«io_ptw_resp_bits_s1_entry_perm_g».getLsbD 0
  let n441 := input.«io_ptw_resp_bits_s1_entry_perm_r».getLsbD 0
  let n438 := input.«io_ptw_resp_bits_s1_entry_perm_u».getLsbD 0
  let n440 := input.«io_ptw_resp_bits_s1_entry_perm_w».getLsbD 0
  let n439 := input.«io_ptw_resp_bits_s1_entry_perm_x».getLsbD 0
  let n445 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 0
  let n446 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 1
  let n447 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 2
  let n448 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 3
  let n449 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 4
  let n450 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 5
  let n451 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 6
  let n452 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 7
  let n453 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 8
  let n454 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 9
  let n455 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 10
  let n456 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 11
  let n457 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 12
  let n458 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 13
  let n459 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 14
  let n460 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 15
  let n461 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 16
  let n462 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 17
  let n463 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 18
  let n464 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 19
  let n465 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 20
  let n466 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 21
  let n467 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 22
  let n468 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 23
  let n469 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 24
  let n470 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 25
  let n471 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 26
  let n472 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 27
  let n473 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 28
  let n474 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 29
  let n475 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 30
  let n476 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 31
  let n477 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 32
  let n478 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 33
  let n479 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 34
  let n480 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 35
  let n481 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 36
  let n482 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 37
  let n483 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 38
  let n484 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 39
  let n485 := input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 40
  let n367 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 0
  let n368 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 1
  let n369 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 2
  let n370 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 3
  let n371 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 4
  let n372 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 5
  let n373 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 6
  let n374 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 7
  let n375 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 8
  let n376 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 9
  let n377 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 10
  let n378 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 11
  let n379 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 12
  let n380 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 13
  let n381 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 14
  let n382 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 15
  let n383 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 16
  let n384 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 17
  let n385 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 18
  let n386 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 19
  let n387 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 20
  let n388 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 21
  let n389 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 22
  let n390 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 23
  let n391 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 24
  let n392 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 25
  let n393 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 26
  let n394 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 27
  let n395 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 28
  let n396 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 29
  let n397 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 30
  let n398 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 31
  let n399 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 32
  let n400 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 33
  let n401 := input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 34
  let n444 := input.«io_ptw_resp_bits_s1_entry_v».getLsbD 0
  let n418 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 0
  let n419 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 1
  let n420 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 2
  let n421 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 3
  let n422 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 4
  let n423 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 5
  let n424 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 6
  let n425 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 7
  let n426 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 8
  let n427 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 9
  let n428 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 10
  let n429 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 11
  let n430 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 12
  let n431 := input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 13
  let n529 := input.«io_ptw_resp_bits_s1_pf».getLsbD 0
  let n489 := input.«io_ptw_resp_bits_s1_ppn_low_0».getLsbD 0
  let n490 := input.«io_ptw_resp_bits_s1_ppn_low_0».getLsbD 1
  let n491 := input.«io_ptw_resp_bits_s1_ppn_low_0».getLsbD 2
  let n492 := input.«io_ptw_resp_bits_s1_ppn_low_1».getLsbD 0
  let n493 := input.«io_ptw_resp_bits_s1_ppn_low_1».getLsbD 1
  let n494 := input.«io_ptw_resp_bits_s1_ppn_low_1».getLsbD 2
  let n495 := input.«io_ptw_resp_bits_s1_ppn_low_2».getLsbD 0
  let n496 := input.«io_ptw_resp_bits_s1_ppn_low_2».getLsbD 1
  let n497 := input.«io_ptw_resp_bits_s1_ppn_low_2».getLsbD 2
  let n498 := input.«io_ptw_resp_bits_s1_ppn_low_3».getLsbD 0
  let n499 := input.«io_ptw_resp_bits_s1_ppn_low_3».getLsbD 1
  let n500 := input.«io_ptw_resp_bits_s1_ppn_low_3».getLsbD 2
  let n501 := input.«io_ptw_resp_bits_s1_ppn_low_4».getLsbD 0
  let n502 := input.«io_ptw_resp_bits_s1_ppn_low_4».getLsbD 1
  let n503 := input.«io_ptw_resp_bits_s1_ppn_low_4».getLsbD 2
  let n504 := input.«io_ptw_resp_bits_s1_ppn_low_5».getLsbD 0
  let n505 := input.«io_ptw_resp_bits_s1_ppn_low_5».getLsbD 1
  let n506 := input.«io_ptw_resp_bits_s1_ppn_low_5».getLsbD 2
  let n507 := input.«io_ptw_resp_bits_s1_ppn_low_6».getLsbD 0
  let n508 := input.«io_ptw_resp_bits_s1_ppn_low_6».getLsbD 1
  let n509 := input.«io_ptw_resp_bits_s1_ppn_low_6».getLsbD 2
  let n510 := input.«io_ptw_resp_bits_s1_ppn_low_7».getLsbD 0
  let n511 := input.«io_ptw_resp_bits_s1_ppn_low_7».getLsbD 1
  let n512 := input.«io_ptw_resp_bits_s1_ppn_low_7».getLsbD 2
  let n521 := input.«io_ptw_resp_bits_s1_pteidx_0».getLsbD 0
  let n522 := input.«io_ptw_resp_bits_s1_pteidx_1».getLsbD 0
  let n523 := input.«io_ptw_resp_bits_s1_pteidx_2».getLsbD 0
  let n524 := input.«io_ptw_resp_bits_s1_pteidx_3».getLsbD 0
  let n525 := input.«io_ptw_resp_bits_s1_pteidx_4».getLsbD 0
  let n526 := input.«io_ptw_resp_bits_s1_pteidx_5».getLsbD 0
  let n527 := input.«io_ptw_resp_bits_s1_pteidx_6».getLsbD 0
  let n528 := input.«io_ptw_resp_bits_s1_pteidx_7».getLsbD 0
  let n513 := input.«io_ptw_resp_bits_s1_valididx_0».getLsbD 0
  let n514 := input.«io_ptw_resp_bits_s1_valididx_1».getLsbD 0
  let n515 := input.«io_ptw_resp_bits_s1_valididx_2».getLsbD 0
  let n516 := input.«io_ptw_resp_bits_s1_valididx_3».getLsbD 0
  let n517 := input.«io_ptw_resp_bits_s1_valididx_4».getLsbD 0
  let n518 := input.«io_ptw_resp_bits_s1_valididx_5».getLsbD 0
  let n519 := input.«io_ptw_resp_bits_s1_valididx_6».getLsbD 0
  let n520 := input.«io_ptw_resp_bits_s1_valididx_7».getLsbD 0
  let n629 := input.«io_ptw_resp_bits_s2_entry_level».getLsbD 0
  let n630 := input.«io_ptw_resp_bits_s2_entry_level».getLsbD 1
  let n583 := input.«io_ptw_resp_bits_s2_entry_n».getLsbD 0
  let n584 := input.«io_ptw_resp_bits_s2_entry_pbmt».getLsbD 0
  let n585 := input.«io_ptw_resp_bits_s2_entry_pbmt».getLsbD 1
  let n625 := input.«io_ptw_resp_bits_s2_entry_perm_a».getLsbD 0
  let n624 := input.«io_ptw_resp_bits_s2_entry_perm_d».getLsbD 0
  let n628 := input.«io_ptw_resp_bits_s2_entry_perm_r».getLsbD 0
  let n627 := input.«io_ptw_resp_bits_s2_entry_perm_w».getLsbD 0
  let n626 := input.«io_ptw_resp_bits_s2_entry_perm_x».getLsbD 0
  let n586 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 0
  let n587 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 1
  let n588 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 2
  let n589 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 3
  let n590 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 4
  let n591 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 5
  let n592 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 6
  let n593 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 7
  let n594 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 8
  let n595 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 9
  let n596 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 10
  let n597 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 11
  let n598 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 12
  let n599 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 13
  let n600 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 14
  let n601 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 15
  let n602 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 16
  let n603 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 17
  let n604 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 18
  let n605 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 19
  let n606 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 20
  let n607 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 21
  let n608 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 22
  let n609 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 23
  let n610 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 24
  let n611 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 25
  let n612 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 26
  let n613 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 27
  let n614 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 28
  let n615 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 29
  let n616 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 30
  let n617 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 31
  let n618 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 32
  let n619 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 33
  let n620 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 34
  let n621 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 35
  let n622 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 36
  let n623 := input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 37
  let n531 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 0
  let n532 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 1
  let n533 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 2
  let n534 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 3
  let n535 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 4
  let n536 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 5
  let n537 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 6
  let n538 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 7
  let n539 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 8
  let n540 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 9
  let n541 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 10
  let n542 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 11
  let n543 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 12
  let n544 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 13
  let n545 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 14
  let n546 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 15
  let n547 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 16
  let n548 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 17
  let n549 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 18
  let n550 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 19
  let n551 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 20
  let n552 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 21
  let n553 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 22
  let n554 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 23
  let n555 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 24
  let n556 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 25
  let n557 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 26
  let n558 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 27
  let n559 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 28
  let n560 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 29
  let n561 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 30
  let n562 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 31
  let n563 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 32
  let n564 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 33
  let n565 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 34
  let n566 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 35
  let n567 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 36
  let n568 := input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 37
  let n569 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 0
  let n570 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 1
  let n571 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 2
  let n572 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 3
  let n573 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 4
  let n574 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 5
  let n575 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 6
  let n576 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 7
  let n577 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 8
  let n578 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 9
  let n579 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 10
  let n580 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 11
  let n581 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 12
  let n582 := input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 13
  let n632 := input.«io_ptw_resp_bits_s2_gaf».getLsbD 0
  let n631 := input.«io_ptw_resp_bits_s2_gpf».getLsbD 0
  let n365 := input.«io_ptw_resp_bits_s2xlate».getLsbD 0
  let n366 := input.«io_ptw_resp_bits_s2xlate».getLsbD 1
  let n364 := input.«io_ptw_resp_valid».getLsbD 0
  let n4 := input.«io_sfence_valid».getLsbD 0
  let n49 := input.«io_tlb_req_0_bits_s2xlate».getLsbD 0
  let n50 := input.«io_tlb_req_0_bits_s2xlate».getLsbD 1
  let n11 := input.«io_tlb_req_0_bits_vpn».getLsbD 0
  let n12 := input.«io_tlb_req_0_bits_vpn».getLsbD 1
  let n13 := input.«io_tlb_req_0_bits_vpn».getLsbD 2
  let n14 := input.«io_tlb_req_0_bits_vpn».getLsbD 3
  let n15 := input.«io_tlb_req_0_bits_vpn».getLsbD 4
  let n16 := input.«io_tlb_req_0_bits_vpn».getLsbD 5
  let n17 := input.«io_tlb_req_0_bits_vpn».getLsbD 6
  let n18 := input.«io_tlb_req_0_bits_vpn».getLsbD 7
  let n19 := input.«io_tlb_req_0_bits_vpn».getLsbD 8
  let n20 := input.«io_tlb_req_0_bits_vpn».getLsbD 9
  let n21 := input.«io_tlb_req_0_bits_vpn».getLsbD 10
  let n22 := input.«io_tlb_req_0_bits_vpn».getLsbD 11
  let n23 := input.«io_tlb_req_0_bits_vpn».getLsbD 12
  let n24 := input.«io_tlb_req_0_bits_vpn».getLsbD 13
  let n25 := input.«io_tlb_req_0_bits_vpn».getLsbD 14
  let n26 := input.«io_tlb_req_0_bits_vpn».getLsbD 15
  let n27 := input.«io_tlb_req_0_bits_vpn».getLsbD 16
  let n28 := input.«io_tlb_req_0_bits_vpn».getLsbD 17
  let n29 := input.«io_tlb_req_0_bits_vpn».getLsbD 18
  let n30 := input.«io_tlb_req_0_bits_vpn».getLsbD 19
  let n31 := input.«io_tlb_req_0_bits_vpn».getLsbD 20
  let n32 := input.«io_tlb_req_0_bits_vpn».getLsbD 21
  let n33 := input.«io_tlb_req_0_bits_vpn».getLsbD 22
  let n34 := input.«io_tlb_req_0_bits_vpn».getLsbD 23
  let n35 := input.«io_tlb_req_0_bits_vpn».getLsbD 24
  let n36 := input.«io_tlb_req_0_bits_vpn».getLsbD 25
  let n37 := input.«io_tlb_req_0_bits_vpn».getLsbD 26
  let n38 := input.«io_tlb_req_0_bits_vpn».getLsbD 27
  let n39 := input.«io_tlb_req_0_bits_vpn».getLsbD 28
  let n40 := input.«io_tlb_req_0_bits_vpn».getLsbD 29
  let n41 := input.«io_tlb_req_0_bits_vpn».getLsbD 30
  let n42 := input.«io_tlb_req_0_bits_vpn».getLsbD 31
  let n43 := input.«io_tlb_req_0_bits_vpn».getLsbD 32
  let n44 := input.«io_tlb_req_0_bits_vpn».getLsbD 33
  let n45 := input.«io_tlb_req_0_bits_vpn».getLsbD 34
  let n46 := input.«io_tlb_req_0_bits_vpn».getLsbD 35
  let n47 := input.«io_tlb_req_0_bits_vpn».getLsbD 36
  let n48 := input.«io_tlb_req_0_bits_vpn».getLsbD 37
  let n10 := input.«io_tlb_req_0_valid».getLsbD 0
  let n51 := input.«io_tlb_resp_ready».getLsbD 0
  let n3 := input.«reset».getLsbD 0
  let n53 := state.regs.getLsbD 0
  let n54 := state.regs.getLsbD 1
  let n55 := state.regs.getLsbD 2
  let n56 := state.regs.getLsbD 3
  let n57 := state.regs.getLsbD 4
  let n58 := state.regs.getLsbD 5
  let n59 := state.regs.getLsbD 6
  let n60 := state.regs.getLsbD 7
  let n61 := state.regs.getLsbD 8
  let n62 := state.regs.getLsbD 9
  let n63 := state.regs.getLsbD 10
  let n64 := state.regs.getLsbD 11
  let n65 := state.regs.getLsbD 12
  let n66 := state.regs.getLsbD 13
  let n67 := state.regs.getLsbD 14
  let n68 := state.regs.getLsbD 15
  let n69 := state.regs.getLsbD 16
  let n70 := state.regs.getLsbD 17
  let n71 := state.regs.getLsbD 18
  let n72 := state.regs.getLsbD 19
  let n73 := state.regs.getLsbD 20
  let n74 := state.regs.getLsbD 21
  let n75 := state.regs.getLsbD 22
  let n76 := state.regs.getLsbD 23
  let n77 := state.regs.getLsbD 24
  let n78 := state.regs.getLsbD 25
  let n79 := state.regs.getLsbD 26
  let n80 := state.regs.getLsbD 27
  let n81 := state.regs.getLsbD 28
  let n82 := state.regs.getLsbD 29
  let n83 := state.regs.getLsbD 30
  let n84 := state.regs.getLsbD 31
  let n85 := state.regs.getLsbD 32
  let n86 := state.regs.getLsbD 33
  let n87 := state.regs.getLsbD 34
  let n88 := state.regs.getLsbD 35
  let n89 := state.regs.getLsbD 36
  let n90 := state.regs.getLsbD 37
  let n91 := state.regs.getLsbD 38
  let n92 := state.regs.getLsbD 39
  let n93 := state.regs.getLsbD 40
  let n94 := state.regs.getLsbD 41
  let n95 := state.regs.getLsbD 42
  let n96 := state.regs.getLsbD 43
  let n97 := state.regs.getLsbD 44
  let n98 := state.regs.getLsbD 45
  let n99 := state.regs.getLsbD 46
  let n100 := state.regs.getLsbD 47
  let n101 := state.regs.getLsbD 48
  let n102 := state.regs.getLsbD 49
  let n103 := state.regs.getLsbD 50
  let n104 := state.regs.getLsbD 51
  let n105 := state.regs.getLsbD 52
  let n106 := state.regs.getLsbD 53
  let n107 := state.regs.getLsbD 54
  let n108 := state.regs.getLsbD 55
  let n109 := state.regs.getLsbD 56
  let n110 := state.regs.getLsbD 57
  let n111 := state.regs.getLsbD 58
  let n112 := state.regs.getLsbD 59
  let n113 := state.regs.getLsbD 60
  let n114 := state.regs.getLsbD 61
  let n115 := state.regs.getLsbD 62
  let n116 := state.regs.getLsbD 63
  let n117 := state.regs.getLsbD 64
  let n118 := state.regs.getLsbD 65
  let n119 := state.regs.getLsbD 66
  let n120 := state.regs.getLsbD 67
  let n121 := state.regs.getLsbD 68
  let n122 := state.regs.getLsbD 69
  let n123 := state.regs.getLsbD 70
  let n124 := state.regs.getLsbD 71
  let n125 := state.regs.getLsbD 72
  let n126 := state.regs.getLsbD 73
  let n127 := state.regs.getLsbD 74
  let n128 := state.regs.getLsbD 75
  let n129 := state.regs.getLsbD 76
  let n130 := state.regs.getLsbD 77
  let n131 := state.regs.getLsbD 78
  let n132 := state.regs.getLsbD 79
  let n133 := state.regs.getLsbD 80
  let n134 := state.regs.getLsbD 81
  let n135 := state.regs.getLsbD 82
  let n136 := state.regs.getLsbD 83
  let n137 := state.regs.getLsbD 84
  let n138 := state.regs.getLsbD 85
  let n139 := state.regs.getLsbD 86
  let n140 := state.regs.getLsbD 87
  let n141 := state.regs.getLsbD 88
  let n142 := state.regs.getLsbD 89
  let n143 := state.regs.getLsbD 90
  let n144 := state.regs.getLsbD 91
  let n145 := state.regs.getLsbD 92
  let n146 := state.regs.getLsbD 93
  let n147 := state.regs.getLsbD 94
  let n148 := state.regs.getLsbD 95
  let n149 := state.regs.getLsbD 96
  let n150 := state.regs.getLsbD 97
  let n151 := state.regs.getLsbD 98
  let n152 := state.regs.getLsbD 99
  let n153 := state.regs.getLsbD 100
  let n154 := state.regs.getLsbD 101
  let n155 := state.regs.getLsbD 102
  let n156 := state.regs.getLsbD 103
  let n157 := state.regs.getLsbD 104
  let n158 := state.regs.getLsbD 105
  let n159 := state.regs.getLsbD 106
  let n160 := state.regs.getLsbD 107
  let n161 := state.regs.getLsbD 108
  let n162 := state.regs.getLsbD 109
  let n163 := state.regs.getLsbD 110
  let n164 := state.regs.getLsbD 111
  let n165 := state.regs.getLsbD 112
  let n166 := state.regs.getLsbD 113
  let n167 := state.regs.getLsbD 114
  let n168 := state.regs.getLsbD 115
  let n169 := state.regs.getLsbD 116
  let n170 := state.regs.getLsbD 117
  let n171 := state.regs.getLsbD 118
  let n172 := state.regs.getLsbD 119
  let n173 := state.regs.getLsbD 120
  let n174 := state.regs.getLsbD 121
  let n175 := state.regs.getLsbD 122
  let n176 := state.regs.getLsbD 123
  let n177 := state.regs.getLsbD 124
  let n178 := state.regs.getLsbD 125
  let n179 := state.regs.getLsbD 126
  let n180 := state.regs.getLsbD 127
  let n181 := state.regs.getLsbD 128
  let n182 := state.regs.getLsbD 129
  let n183 := state.regs.getLsbD 130
  let n184 := state.regs.getLsbD 131
  let n185 := state.regs.getLsbD 132
  let n186 := state.regs.getLsbD 133
  let n187 := state.regs.getLsbD 134
  let n188 := state.regs.getLsbD 135
  let n189 := state.regs.getLsbD 136
  let n190 := state.regs.getLsbD 137
  let n191 := state.regs.getLsbD 138
  let n192 := state.regs.getLsbD 139
  let n193 := state.regs.getLsbD 140
  let n194 := state.regs.getLsbD 141
  let n195 := state.regs.getLsbD 142
  let n196 := state.regs.getLsbD 143
  let n197 := state.regs.getLsbD 144
  let n198 := state.regs.getLsbD 145
  let n199 := state.regs.getLsbD 146
  let n200 := state.regs.getLsbD 147
  let n201 := state.regs.getLsbD 148
  let n202 := state.regs.getLsbD 149
  let n203 := state.regs.getLsbD 150
  let n204 := state.regs.getLsbD 151
  let n205 := state.regs.getLsbD 152
  let n206 := state.regs.getLsbD 153
  let n207 := state.regs.getLsbD 154
  let n208 := state.regs.getLsbD 155
  let n209 := state.regs.getLsbD 156
  let n210 := state.regs.getLsbD 157
  let n211 := state.regs.getLsbD 158
  let n212 := state.regs.getLsbD 159
  let n213 := state.regs.getLsbD 160
  let n214 := state.regs.getLsbD 161
  let n215 := state.regs.getLsbD 162
  let n216 := state.regs.getLsbD 163
  let n217 := state.regs.getLsbD 164
  let n218 := state.regs.getLsbD 165
  let n219 := state.regs.getLsbD 166
  let n220 := state.regs.getLsbD 167
  let n221 := state.regs.getLsbD 168
  let n222 := state.regs.getLsbD 169
  let n223 := state.regs.getLsbD 170
  let n224 := state.regs.getLsbD 171
  let n225 := state.regs.getLsbD 172
  let n226 := state.regs.getLsbD 173
  let n227 := state.regs.getLsbD 174
  let n228 := state.regs.getLsbD 175
  let n229 := state.regs.getLsbD 176
  let n230 := state.regs.getLsbD 177
  let n231 := state.regs.getLsbD 178
  let n232 := state.regs.getLsbD 179
  let n233 := state.regs.getLsbD 180
  let n234 := state.regs.getLsbD 181
  let n235 := state.regs.getLsbD 182
  let n236 := state.regs.getLsbD 183
  let n237 := state.regs.getLsbD 184
  let n238 := state.regs.getLsbD 185
  let n239 := state.regs.getLsbD 186
  let n240 := state.regs.getLsbD 187
  let n241 := state.regs.getLsbD 188
  let n242 := state.regs.getLsbD 189
  let n243 := state.regs.getLsbD 190
  let n244 := state.regs.getLsbD 191
  let n245 := state.regs.getLsbD 192
  let n246 := state.regs.getLsbD 193
  let n247 := state.regs.getLsbD 194
  let n248 := state.regs.getLsbD 195
  let n249 := state.regs.getLsbD 196
  let n250 := state.regs.getLsbD 197
  let n251 := state.regs.getLsbD 198
  let n252 := state.regs.getLsbD 199
  let n253 := state.regs.getLsbD 200
  let n254 := state.regs.getLsbD 201
  let n255 := state.regs.getLsbD 202
  let n256 := state.regs.getLsbD 203
  let n257 := state.regs.getLsbD 204
  let n258 := state.regs.getLsbD 205
  let n259 := state.regs.getLsbD 206
  let n260 := state.regs.getLsbD 207
  let n261 := state.regs.getLsbD 208
  let n262 := state.regs.getLsbD 209
  let n263 := state.regs.getLsbD 210
  let n264 := state.regs.getLsbD 211
  let n265 := state.regs.getLsbD 212
  let n266 := state.regs.getLsbD 213
  let n267 := state.regs.getLsbD 214
  let n268 := state.regs.getLsbD 215
  let n269 := state.regs.getLsbD 216
  let n270 := state.regs.getLsbD 217
  let n271 := state.regs.getLsbD 218
  let n272 := state.regs.getLsbD 219
  let n273 := state.regs.getLsbD 220
  let n274 := state.regs.getLsbD 221
  let n275 := state.regs.getLsbD 222
  let n276 := state.regs.getLsbD 223
  let n277 := state.regs.getLsbD 224
  let n278 := state.regs.getLsbD 225
  let n279 := state.regs.getLsbD 226
  let n280 := state.regs.getLsbD 227
  let n281 := state.regs.getLsbD 228
  let n282 := state.regs.getLsbD 229
  let n283 := state.regs.getLsbD 230
  let n284 := state.regs.getLsbD 231
  let n285 := state.regs.getLsbD 232
  let n286 := state.regs.getLsbD 233
  let n287 := state.regs.getLsbD 234
  let n288 := state.regs.getLsbD 235
  let n289 := state.regs.getLsbD 236
  let n290 := state.regs.getLsbD 237
  let n291 := state.regs.getLsbD 238
  let n292 := state.regs.getLsbD 239
  let n293 := state.regs.getLsbD 240
  let n294 := state.regs.getLsbD 241
  let n295 := state.regs.getLsbD 242
  let n296 := state.regs.getLsbD 243
  let n297 := state.regs.getLsbD 244
  let n298 := state.regs.getLsbD 245
  let n299 := state.regs.getLsbD 246
  let n300 := state.regs.getLsbD 247
  let n301 := state.regs.getLsbD 248
  let n302 := state.regs.getLsbD 249
  let n303 := state.regs.getLsbD 250
  let n304 := state.regs.getLsbD 251
  let n305 := state.regs.getLsbD 252
  let n306 := state.regs.getLsbD 253
  let n307 := state.regs.getLsbD 254
  let n308 := state.regs.getLsbD 255
  let n309 := state.regs.getLsbD 256
  let n310 := state.regs.getLsbD 257
  let n311 := state.regs.getLsbD 258
  let n312 := state.regs.getLsbD 259
  let n313 := state.regs.getLsbD 260
  let n314 := state.regs.getLsbD 261
  let n315 := state.regs.getLsbD 262
  let n316 := state.regs.getLsbD 263
  let n317 := state.regs.getLsbD 264
  let n318 := state.regs.getLsbD 265
  let n319 := state.regs.getLsbD 266
  let n320 := state.regs.getLsbD 267
  let n323 := state.regs.getLsbD 268
  let n324 := state.regs.getLsbD 269
  let n325 := state.regs.getLsbD 270
  let n326 := state.regs.getLsbD 271
  let n327 := state.regs.getLsbD 272
  let n328 := state.regs.getLsbD 273
  let n329 := state.regs.getLsbD 274
  let n330 := state.regs.getLsbD 275
  let n331 := state.regs.getLsbD 276
  let n332 := state.regs.getLsbD 277
  let n333 := state.regs.getLsbD 278
  let n334 := state.regs.getLsbD 279
  let n335 := state.regs.getLsbD 280
  let n336 := state.regs.getLsbD 281
  let n337 := state.regs.getLsbD 282
  let n338 := state.regs.getLsbD 283
  let n339 := state.regs.getLsbD 284
  let n340 := state.regs.getLsbD 285
  let n341 := state.regs.getLsbD 286
  let n342 := state.regs.getLsbD 287
  let n343 := state.regs.getLsbD 288
  let n344 := state.regs.getLsbD 289
  let n345 := state.regs.getLsbD 290
  let n346 := state.regs.getLsbD 291
  let n347 := state.regs.getLsbD 292
  let n348 := state.regs.getLsbD 293
  let n349 := state.regs.getLsbD 294
  let n350 := state.regs.getLsbD 295
  let n351 := state.regs.getLsbD 296
  let n352 := state.regs.getLsbD 297
  let n353 := state.regs.getLsbD 298
  let n354 := state.regs.getLsbD 299
  let n355 := state.regs.getLsbD 300
  let n356 := state.regs.getLsbD 301
  let n357 := state.regs.getLsbD 302
  let n358 := state.regs.getLsbD 303
  let n359 := state.regs.getLsbD 304
  let n360 := state.regs.getLsbD 305
  let n361 := state.regs.getLsbD 306
  let n362 := state.regs.getLsbD 307
  let n943 := state.regs.getLsbD 308
  let n944 := state.regs.getLsbD 309
  let n959 := state.regs.getLsbD 310
  let n961 := state.regs.getLsbD 311
  let n52 := if n3 then false else n961
  let n322 := if n3 then false else n959
  let n948 := n4 || n5
  let n363 := !n52
  let n951 := n51 && n52
  let n9 := !n322
  let n953 := n321 && n322
  let n947 := n948 || n6
  let n949 := n363 && n364
  let n952 := n951 || n944
  let n955 := n9 && n10
  let n954 := n953 || n944
  let n946 := n947 || n7
  let n633 := if n949 then n632 else n320
  let n634 := if n949 then n631 else n319
  let n635 := if n949 then n629 else n317
  let n636 := if n949 then n630 else n318
  let n637 := if n949 then n628 else n316
  let n638 := if n949 then n627 else n315
  let n639 := if n949 then n626 else n314
  let n640 := if n949 then n625 else n313
  let n641 := if n949 then n624 else n312
  let n642 := if n949 then n586 else n274
  let n643 := if n949 then n587 else n275
  let n644 := if n949 then n588 else n276
  let n645 := if n949 then n589 else n277
  let n646 := if n949 then n590 else n278
  let n647 := if n949 then n591 else n279
  let n648 := if n949 then n592 else n280
  let n649 := if n949 then n593 else n281
  let n650 := if n949 then n594 else n282
  let n651 := if n949 then n595 else n283
  let n652 := if n949 then n596 else n284
  let n653 := if n949 then n597 else n285
  let n654 := if n949 then n598 else n286
  let n655 := if n949 then n599 else n287
  let n656 := if n949 then n600 else n288
  let n657 := if n949 then n601 else n289
  let n658 := if n949 then n602 else n290
  let n659 := if n949 then n603 else n291
  let n660 := if n949 then n604 else n292
  let n661 := if n949 then n605 else n293
  let n662 := if n949 then n606 else n294
  let n663 := if n949 then n607 else n295
  let n664 := if n949 then n608 else n296
  let n665 := if n949 then n609 else n297
  let n666 := if n949 then n610 else n298
  let n667 := if n949 then n611 else n299
  let n668 := if n949 then n612 else n300
  let n669 := if n949 then n613 else n301
  let n670 := if n949 then n614 else n302
  let n671 := if n949 then n615 else n303
  let n672 := if n949 then n616 else n304
  let n673 := if n949 then n617 else n305
  let n674 := if n949 then n618 else n306
  let n675 := if n949 then n619 else n307
  let n676 := if n949 then n620 else n308
  let n677 := if n949 then n621 else n309
  let n678 := if n949 then n622 else n310
  let n679 := if n949 then n623 else n311
  let n680 := if n949 then n584 else n272
  let n681 := if n949 then n585 else n273
  let n682 := if n949 then n583 else n271
  let n683 := if n949 then n569 else n257
  let n684 := if n949 then n570 else n258
  let n685 := if n949 then n571 else n259
  let n686 := if n949 then n572 else n260
  let n687 := if n949 then n573 else n261
  let n688 := if n949 then n574 else n262
  let n689 := if n949 then n575 else n263
  let n690 := if n949 then n576 else n264
  let n691 := if n949 then n577 else n265
  let n692 := if n949 then n578 else n266
  let n693 := if n949 then n579 else n267
  let n694 := if n949 then n580 else n268
  let n695 := if n949 then n581 else n269
  let n696 := if n949 then n582 else n270
  let n697 := if n949 then n531 else n219
  let n698 := if n949 then n532 else n220
  let n699 := if n949 then n533 else n221
  let n700 := if n949 then n534 else n222
  let n701 := if n949 then n535 else n223
  let n702 := if n949 then n536 else n224
  let n703 := if n949 then n537 else n225
  let n704 := if n949 then n538 else n226
  let n705 := if n949 then n539 else n227
  let n706 := if n949 then n540 else n228
  let n707 := if n949 then n541 else n229
  let n708 := if n949 then n542 else n230
  let n709 := if n949 then n543 else n231
  let n710 := if n949 then n544 else n232
  let n711 := if n949 then n545 else n233
  let n712 := if n949 then n546 else n234
  let n713 := if n949 then n547 else n235
  let n714 := if n949 then n548 else n236
  let n715 := if n949 then n549 else n237
  let n716 := if n949 then n550 else n238
  let n717 := if n949 then n551 else n239
  let n718 := if n949 then n552 else n240
  let n719 := if n949 then n553 else n241
  let n720 := if n949 then n554 else n242
  let n721 := if n949 then n555 else n243
  let n722 := if n949 then n556 else n244
  let n723 := if n949 then n557 else n245
  let n724 := if n949 then n558 else n246
  let n725 := if n949 then n559 else n247
  let n726 := if n949 then n560 else n248
  let n727 := if n949 then n561 else n249
  let n728 := if n949 then n562 else n250
  let n729 := if n949 then n563 else n251
  let n730 := if n949 then n564 else n252
  let n731 := if n949 then n565 else n253
  let n732 := if n949 then n566 else n254
  let n733 := if n949 then n567 else n255
  let n734 := if n949 then n568 else n256
  let n735 := if n949 then n530 else n218
  let n736 := if n949 then n529 else n217
  let n737 := if n949 then n528 else n216
  let n738 := if n949 then n527 else n215
  let n739 := if n949 then n526 else n214
  let n740 := if n949 then n525 else n213
  let n741 := if n949 then n524 else n212
  let n742 := if n949 then n523 else n211
  let n743 := if n949 then n522 else n210
  let n744 := if n949 then n521 else n209
  let n745 := if n949 then n520 else n208
  let n746 := if n949 then n519 else n207
  let n747 := if n949 then n518 else n206
  let n748 := if n949 then n517 else n205
  let n749 := if n949 then n516 else n204
  let n750 := if n949 then n515 else n203
  let n751 := if n949 then n514 else n202
  let n752 := if n949 then n513 else n201
  let n753 := if n949 then n510 else n198
  let n754 := if n949 then n511 else n199
  let n755 := if n949 then n512 else n200
  let n756 := if n949 then n507 else n195
  let n757 := if n949 then n508 else n196
  let n758 := if n949 then n509 else n197
  let n759 := if n949 then n504 else n192
  let n760 := if n949 then n505 else n193
  let n761 := if n949 then n506 else n194
  let n762 := if n949 then n501 else n189
  let n763 := if n949 then n502 else n190
  let n764 := if n949 then n503 else n191
  let n765 := if n949 then n498 else n186
  let n766 := if n949 then n499 else n187
  let n767 := if n949 then n500 else n188
  let n768 := if n949 then n495 else n183
  let n769 := if n949 then n496 else n184
  let n770 := if n949 then n497 else n185
  let n771 := if n949 then n492 else n180
  let n772 := if n949 then n493 else n181
  let n773 := if n949 then n494 else n182
  let n774 := if n949 then n489 else n177
  let n775 := if n949 then n490 else n178
  let n776 := if n949 then n491 else n179
  let n777 := if n949 then n486 else n174
  let n778 := if n949 then n487 else n175
  let n779 := if n949 then n488 else n176
  let n780 := if n949 then n445 else n133
  let n781 := if n949 then n446 else n134
  let n782 := if n949 then n447 else n135
  let n783 := if n949 then n448 else n136
  let n784 := if n949 then n449 else n137
  let n785 := if n949 then n450 else n138
  let n786 := if n949 then n451 else n139
  let n787 := if n949 then n452 else n140
  let n788 := if n949 then n453 else n141
  let n789 := if n949 then n454 else n142
  let n790 := if n949 then n455 else n143
  let n791 := if n949 then n456 else n144
  let n792 := if n949 then n457 else n145
  let n793 := if n949 then n458 else n146
  let n794 := if n949 then n459 else n147
  let n795 := if n949 then n460 else n148
  let n796 := if n949 then n461 else n149
  let n797 := if n949 then n462 else n150
  let n798 := if n949 then n463 else n151
  let n799 := if n949 then n464 else n152
  let n800 := if n949 then n465 else n153
  let n801 := if n949 then n466 else n154
  let n802 := if n949 then n467 else n155
  let n803 := if n949 then n468 else n156
  let n804 := if n949 then n469 else n157
  let n805 := if n949 then n470 else n158
  let n806 := if n949 then n471 else n159
  let n807 := if n949 then n472 else n160
  let n808 := if n949 then n473 else n161
  let n809 := if n949 then n474 else n162
  let n810 := if n949 then n475 else n163
  let n811 := if n949 then n476 else n164
  let n812 := if n949 then n477 else n165
  let n813 := if n949 then n478 else n166
  let n814 := if n949 then n479 else n167
  let n815 := if n949 then n480 else n168
  let n816 := if n949 then n481 else n169
  let n817 := if n949 then n482 else n170
  let n818 := if n949 then n483 else n171
  let n819 := if n949 then n484 else n172
  let n820 := if n949 then n485 else n173
  let n821 := if n949 then n444 else n132
  let n822 := if n949 then n442 else n130
  let n823 := if n949 then n443 else n131
  let n824 := if n949 then n441 else n129
  let n825 := if n949 then n440 else n128
  let n826 := if n949 then n439 else n127
  let n827 := if n949 then n438 else n126
  let n828 := if n949 then n437 else n125
  let n829 := if n949 then n436 else n124
  let n830 := if n949 then n435 else n123
  let n831 := if n949 then n433 else n121
  let n832 := if n949 then n434 else n122
  let n833 := if n949 then n432 else n120
  let n834 := if n949 then n418 else n106
  let n835 := if n949 then n419 else n107
  let n836 := if n949 then n420 else n108
  let n837 := if n949 then n421 else n109
  let n838 := if n949 then n422 else n110
  let n839 := if n949 then n423 else n111
  let n840 := if n949 then n424 else n112
  let n841 := if n949 then n425 else n113
  let n842 := if n949 then n426 else n114
  let n843 := if n949 then n427 else n115
  let n844 := if n949 then n428 else n116
  let n845 := if n949 then n429 else n117
  let n846 := if n949 then n430 else n118
  let n847 := if n949 then n431 else n119
  let n848 := if n949 then n402 else n90
  let n849 := if n949 then n403 else n91
  let n850 := if n949 then n404 else n92
  let n851 := if n949 then n405 else n93
  let n852 := if n949 then n406 else n94
  let n853 := if n949 then n407 else n95
  let n854 := if n949 then n408 else n96
  let n855 := if n949 then n409 else n97
  let n856 := if n949 then n410 else n98
  let n857 := if n949 then n411 else n99
  let n858 := if n949 then n412 else n100
  let n859 := if n949 then n413 else n101
  let n860 := if n949 then n414 else n102
  let n861 := if n949 then n415 else n103
  let n862 := if n949 then n416 else n104
  let n863 := if n949 then n417 else n105
  let n864 := if n949 then n367 else n55
  let n865 := if n949 then n368 else n56
  let n866 := if n949 then n369 else n57
  let n867 := if n949 then n370 else n58
  let n868 := if n949 then n371 else n59
  let n869 := if n949 then n372 else n60
  let n870 := if n949 then n373 else n61
  let n871 := if n949 then n374 else n62
  let n872 := if n949 then n375 else n63
  let n873 := if n949 then n376 else n64
  let n874 := if n949 then n377 else n65
  let n875 := if n949 then n378 else n66
  let n876 := if n949 then n379 else n67
  let n877 := if n949 then n380 else n68
  let n878 := if n949 then n381 else n69
  let n879 := if n949 then n382 else n70
  let n880 := if n949 then n383 else n71
  let n881 := if n949 then n384 else n72
  let n882 := if n949 then n385 else n73
  let n883 := if n949 then n386 else n74
  let n884 := if n949 then n387 else n75
  let n885 := if n949 then n388 else n76
  let n886 := if n949 then n389 else n77
  let n887 := if n949 then n390 else n78
  let n888 := if n949 then n391 else n79
  let n889 := if n949 then n392 else n80
  let n890 := if n949 then n393 else n81
  let n891 := if n949 then n394 else n82
  let n892 := if n949 then n395 else n83
  let n893 := if n949 then n396 else n84
  let n894 := if n949 then n397 else n85
  let n895 := if n949 then n398 else n86
  let n896 := if n949 then n399 else n87
  let n897 := if n949 then n400 else n88
  let n898 := if n949 then n401 else n89
  let n899 := if n949 then n365 else n53
  let n900 := if n949 then n366 else n54
  let n950 := n949 || n52
  let n957 := !n952
  let n901 := if n955 then n49 else n361
  let n902 := if n955 then n50 else n362
  let n903 := if n955 then n11 else n323
  let n904 := if n955 then n12 else n324
  let n905 := if n955 then n13 else n325
  let n906 := if n955 then n14 else n326
  let n907 := if n955 then n15 else n327
  let n908 := if n955 then n16 else n328
  let n909 := if n955 then n17 else n329
  let n910 := if n955 then n18 else n330
  let n911 := if n955 then n19 else n331
  let n912 := if n955 then n20 else n332
  let n913 := if n955 then n21 else n333
  let n914 := if n955 then n22 else n334
  let n915 := if n955 then n23 else n335
  let n916 := if n955 then n24 else n336
  let n917 := if n955 then n25 else n337
  let n918 := if n955 then n26 else n338
  let n919 := if n955 then n27 else n339
  let n920 := if n955 then n28 else n340
  let n921 := if n955 then n29 else n341
  let n922 := if n955 then n30 else n342
  let n923 := if n955 then n31 else n343
  let n924 := if n955 then n32 else n344
  let n925 := if n955 then n33 else n345
  let n926 := if n955 then n34 else n346
  let n927 := if n955 then n35 else n347
  let n928 := if n955 then n36 else n348
  let n929 := if n955 then n37 else n349
  let n930 := if n955 then n38 else n350
  let n931 := if n955 then n39 else n351
  let n932 := if n955 then n40 else n352
  let n933 := if n955 then n41 else n353
  let n934 := if n955 then n42 else n354
  let n935 := if n955 then n43 else n355
  let n936 := if n955 then n44 else n356
  let n937 := if n955 then n45 else n357
  let n938 := if n955 then n46 else n358
  let n939 := if n955 then n47 else n359
  let n940 := if n955 then n48 else n360
  let n956 := n955 || n322
  let n958 := !n954
  let n945 := n946 || n8
  let n942 := n957 && n950
  let n941 := n958 && n956
  let n962 := if n3 then false else n942
  let n960 := if n3 then false else n941
  let next : State := { regs := if clockEdge then BitVec.ofNat _ (RTL2Lean.packChunks [
    [n899, n900, n864, n865, n866, n867, n868, n869, n870, n871, n872, n873, n874, n875, n876, n877, n878, n879, n880, n881, n882, n883, n884, n885, n886, n887, n888, n889, n890, n891, n892, n893, n894, n895, n896, n897, n898, n848, n849, n850, n851, n852, n853, n854, n855, n856, n857, n858, n859, n860, n861, n862, n863, n834, n835, n836, n837, n838, n839, n840, n841, n842, n843, n844, n845, n846, n847, n833, n831, n832, n830, n829, n828, n827, n826, n825, n824, n822, n823, n821, n780, n781, n782, n783, n784, n785, n786, n787, n788, n789, n790, n791, n792, n793, n794, n795, n796, n797, n798, n799, n800, n801, n802, n803, n804, n805, n806, n807, n808, n809, n810, n811, n812, n813, n814, n815, n816, n817, n818, n819, n820, n777, n778, n779, n774, n775, n776, n771, n772, n773, n768, n769, n770, n765, n766, n767, n762, n763, n764, n759, n760, n761, n756, n757, n758, n753, n754, n755, n752, n751, n750, n749, n748, n747, n746, n745, n744, n743, n742, n741, n740, n739, n738, n737, n736, n735, n697, n698, n699, n700, n701, n702, n703, n704, n705, n706, n707, n708, n709, n710, n711, n712, n713, n714, n715, n716, n717, n718, n719, n720, n721, n722, n723, n724, n725, n726, n727, n728, n729, n730, n731, n732, n733, n734, n683, n684, n685, n686, n687, n688, n689, n690, n691, n692, n693, n694, n695, n696, n682, n680, n681, n642, n643, n644, n645, n646, n647, n648, n649, n650, n651, n652, n653, n654, n655, n656, n657, n658, n659, n660, n661, n662, n663, n664, n665, n666, n667, n668, n669, n670, n671, n672, n673, n674, n675, n676],
    [n677, n678, n679, n641, n640, n639, n638, n637, n635, n636, n634, n633, n903, n904, n905, n906, n907, n908, n909, n910, n911, n912, n913, n914, n915, n916, n917, n918, n919, n920, n921, n922, n923, n924, n925, n926, n927, n928, n929, n930, n931, n932, n933, n934, n935, n936, n937, n938, n939, n940, n901, n902, n945, n943, n960, n962]]) else BitVec.ofNat _ (RTL2Lean.packChunks [
    [n53, n54, n55, n56, n57, n58, n59, n60, n61, n62, n63, n64, n65, n66, n67, n68, n69, n70, n71, n72, n73, n74, n75, n76, n77, n78, n79, n80, n81, n82, n83, n84, n85, n86, n87, n88, n89, n90, n91, n92, n93, n94, n95, n96, n97, n98, n99, n100, n101, n102, n103, n104, n105, n106, n107, n108, n109, n110, n111, n112, n113, n114, n115, n116, n117, n118, n119, n120, n121, n122, n123, n124, n125, n126, n127, n128, n129, n130, n131, n132, n133, n134, n135, n136, n137, n138, n139, n140, n141, n142, n143, n144, n145, n146, n147, n148, n149, n150, n151, n152, n153, n154, n155, n156, n157, n158, n159, n160, n161, n162, n163, n164, n165, n166, n167, n168, n169, n170, n171, n172, n173, n174, n175, n176, n177, n178, n179, n180, n181, n182, n183, n184, n185, n186, n187, n188, n189, n190, n191, n192, n193, n194, n195, n196, n197, n198, n199, n200, n201, n202, n203, n204, n205, n206, n207, n208, n209, n210, n211, n212, n213, n214, n215, n216, n217, n218, n219, n220, n221, n222, n223, n224, n225, n226, n227, n228, n229, n230, n231, n232, n233, n234, n235, n236, n237, n238, n239, n240, n241, n242, n243, n244, n245, n246, n247, n248, n249, n250, n251, n252, n253, n254, n255, n256, n257, n258, n259, n260, n261, n262, n263, n264, n265, n266, n267, n268, n269, n270, n271, n272, n273, n274, n275, n276, n277, n278, n279, n280, n281, n282, n283, n284, n285, n286, n287, n288, n289, n290, n291, n292, n293, n294, n295, n296, n297, n298, n299, n300, n301, n302, n303, n304, n305, n306, n307, n308],
    [n309, n310, n311, n312, n313, n314, n315, n316, n317, n318, n319, n320, n323, n324, n325, n326, n327, n328, n329, n330, n331, n332, n333, n334, n335, n336, n337, n338, n339, n340, n341, n342, n343, n344, n345, n346, n347, n348, n349, n350, n351, n352, n353, n354, n355, n356, n357, n358, n359, n360, n361, n362, n943, n944, n322, n52]]) }
  (next, ⟨{ «io_ptw_req_0_bits_s2xlate» := BitVec.ofNat _ (RTL2Lean.pack [n361, n362]), «io_ptw_req_0_bits_vpn» := BitVec.ofNat _ (RTL2Lean.pack [n323, n324, n325, n326, n327, n328, n329, n330, n331, n332, n333, n334, n335, n336, n337, n338, n339, n340, n341, n342, n343, n344, n345, n346, n347, n348, n349, n350, n351, n352, n353, n354, n355, n356, n357, n358, n359, n360]), «io_ptw_req_0_valid» := BitVec.ofNat _ (RTL2Lean.pack [n322]), «io_ptw_resp_ready» := BitVec.ofNat _ (RTL2Lean.pack [n363]), «io_tlb_req_0_ready» := BitVec.ofNat _ (RTL2Lean.pack [n9]), «io_tlb_resp_bits_s1_addr_low» := BitVec.ofNat _ (RTL2Lean.pack [n174, n175, n176]), «io_tlb_resp_bits_s1_af» := BitVec.ofNat _ (RTL2Lean.pack [n218]), «io_tlb_resp_bits_s1_entry_asid» := BitVec.ofNat _ (RTL2Lean.pack [n90, n91, n92, n93, n94, n95, n96, n97, n98, n99, n100, n101, n102, n103, n104, n105]), «io_tlb_resp_bits_s1_entry_level» := BitVec.ofNat _ (RTL2Lean.pack [n130, n131]), «io_tlb_resp_bits_s1_entry_n» := BitVec.ofNat _ (RTL2Lean.pack [n120]), «io_tlb_resp_bits_s1_entry_pbmt» := BitVec.ofNat _ (RTL2Lean.pack [n121, n122]), «io_tlb_resp_bits_s1_entry_perm_a» := BitVec.ofNat _ (RTL2Lean.pack [n124]), «io_tlb_resp_bits_s1_entry_perm_d» := BitVec.ofNat _ (RTL2Lean.pack [n123]), «io_tlb_resp_bits_s1_entry_perm_g» := BitVec.ofNat _ (RTL2Lean.pack [n125]), «io_tlb_resp_bits_s1_entry_perm_r» := BitVec.ofNat _ (RTL2Lean.pack [n129]), «io_tlb_resp_bits_s1_entry_perm_u» := BitVec.ofNat _ (RTL2Lean.pack [n126]), «io_tlb_resp_bits_s1_entry_perm_w» := BitVec.ofNat _ (RTL2Lean.pack [n128]), «io_tlb_resp_bits_s1_entry_perm_x» := BitVec.ofNat _ (RTL2Lean.pack [n127]), «io_tlb_resp_bits_s1_entry_ppn» := BitVec.ofNat _ (RTL2Lean.pack [n133, n134, n135, n136, n137, n138, n139, n140, n141, n142, n143, n144, n145, n146, n147, n148, n149, n150, n151, n152, n153, n154, n155, n156, n157, n158, n159, n160, n161, n162, n163, n164, n165, n166, n167, n168, n169, n170, n171, n172, n173]), «io_tlb_resp_bits_s1_entry_tag» := BitVec.ofNat _ (RTL2Lean.pack [n55, n56, n57, n58, n59, n60, n61, n62, n63, n64, n65, n66, n67, n68, n69, n70, n71, n72, n73, n74, n75, n76, n77, n78, n79, n80, n81, n82, n83, n84, n85, n86, n87, n88, n89]), «io_tlb_resp_bits_s1_entry_v» := BitVec.ofNat _ (RTL2Lean.pack [n132]), «io_tlb_resp_bits_s1_entry_vmid» := BitVec.ofNat _ (RTL2Lean.pack [n106, n107, n108, n109, n110, n111, n112, n113, n114, n115, n116, n117, n118, n119]), «io_tlb_resp_bits_s1_pf» := BitVec.ofNat _ (RTL2Lean.pack [n217]), «io_tlb_resp_bits_s1_ppn_low_0» := BitVec.ofNat _ (RTL2Lean.pack [n177, n178, n179]), «io_tlb_resp_bits_s1_ppn_low_1» := BitVec.ofNat _ (RTL2Lean.pack [n180, n181, n182]), «io_tlb_resp_bits_s1_ppn_low_2» := BitVec.ofNat _ (RTL2Lean.pack [n183, n184, n185]), «io_tlb_resp_bits_s1_ppn_low_3» := BitVec.ofNat _ (RTL2Lean.pack [n186, n187, n188]), «io_tlb_resp_bits_s1_ppn_low_4» := BitVec.ofNat _ (RTL2Lean.pack [n189, n190, n191]), «io_tlb_resp_bits_s1_ppn_low_5» := BitVec.ofNat _ (RTL2Lean.pack [n192, n193, n194]), «io_tlb_resp_bits_s1_ppn_low_6» := BitVec.ofNat _ (RTL2Lean.pack [n195, n196, n197]), «io_tlb_resp_bits_s1_ppn_low_7» := BitVec.ofNat _ (RTL2Lean.pack [n198, n199, n200]), «io_tlb_resp_bits_s1_pteidx_0» := BitVec.ofNat _ (RTL2Lean.pack [n209]), «io_tlb_resp_bits_s1_pteidx_1» := BitVec.ofNat _ (RTL2Lean.pack [n210]), «io_tlb_resp_bits_s1_pteidx_2» := BitVec.ofNat _ (RTL2Lean.pack [n211]), «io_tlb_resp_bits_s1_pteidx_3» := BitVec.ofNat _ (RTL2Lean.pack [n212]), «io_tlb_resp_bits_s1_pteidx_4» := BitVec.ofNat _ (RTL2Lean.pack [n213]), «io_tlb_resp_bits_s1_pteidx_5» := BitVec.ofNat _ (RTL2Lean.pack [n214]), «io_tlb_resp_bits_s1_pteidx_6» := BitVec.ofNat _ (RTL2Lean.pack [n215]), «io_tlb_resp_bits_s1_pteidx_7» := BitVec.ofNat _ (RTL2Lean.pack [n216]), «io_tlb_resp_bits_s1_valididx_0» := BitVec.ofNat _ (RTL2Lean.pack [n201]), «io_tlb_resp_bits_s1_valididx_1» := BitVec.ofNat _ (RTL2Lean.pack [n202]), «io_tlb_resp_bits_s1_valididx_2» := BitVec.ofNat _ (RTL2Lean.pack [n203]), «io_tlb_resp_bits_s1_valididx_3» := BitVec.ofNat _ (RTL2Lean.pack [n204]), «io_tlb_resp_bits_s1_valididx_4» := BitVec.ofNat _ (RTL2Lean.pack [n205]), «io_tlb_resp_bits_s1_valididx_5» := BitVec.ofNat _ (RTL2Lean.pack [n206]), «io_tlb_resp_bits_s1_valididx_6» := BitVec.ofNat _ (RTL2Lean.pack [n207]), «io_tlb_resp_bits_s1_valididx_7» := BitVec.ofNat _ (RTL2Lean.pack [n208]), «io_tlb_resp_bits_s2_entry_level» := BitVec.ofNat _ (RTL2Lean.pack [n317, n318]), «io_tlb_resp_bits_s2_entry_n» := BitVec.ofNat _ (RTL2Lean.pack [n271]), «io_tlb_resp_bits_s2_entry_pbmt» := BitVec.ofNat _ (RTL2Lean.pack [n272, n273]), «io_tlb_resp_bits_s2_entry_perm_a» := BitVec.ofNat _ (RTL2Lean.pack [n313]), «io_tlb_resp_bits_s2_entry_perm_d» := BitVec.ofNat _ (RTL2Lean.pack [n312]), «io_tlb_resp_bits_s2_entry_perm_r» := BitVec.ofNat _ (RTL2Lean.pack [n316]), «io_tlb_resp_bits_s2_entry_perm_w» := BitVec.ofNat _ (RTL2Lean.pack [n315]), «io_tlb_resp_bits_s2_entry_perm_x» := BitVec.ofNat _ (RTL2Lean.pack [n314]), «io_tlb_resp_bits_s2_entry_ppn» := BitVec.ofNat _ (RTL2Lean.pack [n274, n275, n276, n277, n278, n279, n280, n281, n282, n283, n284, n285, n286, n287, n288, n289, n290, n291, n292, n293, n294, n295, n296, n297, n298, n299, n300, n301, n302, n303, n304, n305, n306, n307, n308, n309, n310, n311]), «io_tlb_resp_bits_s2_entry_tag» := BitVec.ofNat _ (RTL2Lean.pack [n219, n220, n221, n222, n223, n224, n225, n226, n227, n228, n229, n230, n231, n232, n233, n234, n235, n236, n237, n238, n239, n240, n241, n242, n243, n244, n245, n246, n247, n248, n249, n250, n251, n252, n253, n254, n255, n256]), «io_tlb_resp_bits_s2_entry_vmid» := BitVec.ofNat _ (RTL2Lean.pack [n257, n258, n259, n260, n261, n262, n263, n264, n265, n266, n267, n268, n269, n270]), «io_tlb_resp_bits_s2_gaf» := BitVec.ofNat _ (RTL2Lean.pack [n320]), «io_tlb_resp_bits_s2_gpf» := BitVec.ofNat _ (RTL2Lean.pack [n319]), «io_tlb_resp_bits_s2xlate» := BitVec.ofNat _ (RTL2Lean.pack [n53, n54]), «io_tlb_resp_valid» := BitVec.ofNat _ (RTL2Lean.pack [n52]) }, #[], #[]⟩)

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

end Model
