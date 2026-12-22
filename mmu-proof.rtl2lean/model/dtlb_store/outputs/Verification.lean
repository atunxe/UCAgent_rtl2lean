import «top_store»
import Lean

open Lean

namespace Verification

/-- Lift an initial fact and one-step preservation to every formal timestep. -/
theorem invariantAt (inv : Model.State → Prop) (s : Model.State) (u : Nat → Model.Inputs)
    (base : inv s) (preserve : ∀ t i, inv t → inv (Model.step t i).1) (n : Nat) :
    inv (Model.stateAt s u n) := by
  induction n with
  | zero => exact base
  | succ k ih => exact preserve _ _ ih

/-- A commuting one-step diagram gives equality at every trace prefix. -/
def abstractAt {α : Type} (advance : α → Model.Inputs → α)
    (initial : α) (u : Nat → Model.Inputs) : Nat → α
  | 0 => initial
  | n+1 => advance (abstractAt advance initial u n) (u n)

theorem refinesAt {α : Type} (observe : Model.State → α) (advance : α → Model.Inputs → α)
    (commute : ∀ t i, observe (Model.step t i).1 = advance (observe t) i)
    (s : Model.State) (u : Nat → Model.Inputs) (n : Nat) :
    observe (Model.stateAt s u n) = abstractAt advance (observe s) u n := by
  induction n with
  | zero => rfl
  | succ k ih => rw [Model.stateAt, commute, ih, abstractAt]

-- The converter substitutes the concrete register width and the input codec.
structure Trace where
  initial : BitVec 23 := 0
  inputs : List Model.Inputs

def Trace.frames (trace : Trace) : List Model.Frame :=
  Model.runPrefix (Model.initialState trace.initial) trace.inputs

def Trace.admissibleFrames (trace : Trace) : List Model.Frame :=
  trace.frames.takeWhile Model.assumes

def Trace.firstEvent (trace : Trace) (index : Nat) (event : RTL2Lean.Event) : Option Nat :=
  trace.admissibleFrames.findIdx? (fun frame => frame.events[index]? == some event)

def Trace.verifies (trace : Trace) (index cycle : Nat) (event : RTL2Lean.Event) : Bool :=
  trace.firstEvent index event == some cycle

def bitsJson (value : Nat) : Json :=
  toJson ("0x" ++ String.mk (Nat.toDigits 16 value))

def initialWordAt (positions : Array Nat) (word : Nat) : Nat :=
  (positions.foldl (fun (index, encoded) position =>
    (index + 1, encoded + (((word >>> index) % 2) <<< position))) (0, 0)).2

def inputWidth : Nat := 715
def freeInitialBits : Nat := 22
def initialFromWord (word : Nat) : BitVec 23 := BitVec.ofNat _ (initialWordAt #[0, 1, 2, 3, 4, 5, 6, 7, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22] (word >>> 0))
def inputFromWord (word : Nat) : Model.Inputs := {
  «io_csr_hgatp_changed» := BitVec.ofNat _ (word >>> 0)
  «io_csr_hgatp_mode» := BitVec.ofNat _ (word >>> 1)
  «io_csr_hgatp_vmid» := BitVec.ofNat _ (word >>> 5)
  «io_csr_mbmc_BME» := BitVec.ofNat _ (word >>> 21)
  «io_csr_mbmc_CMODE» := BitVec.ofNat _ (word >>> 22)
  «io_csr_pmm_henvcfg» := BitVec.ofNat _ (word >>> 23)
  «io_csr_pmm_hstatus» := BitVec.ofNat _ (word >>> 25)
  «io_csr_pmm_menvcfg» := BitVec.ofNat _ (word >>> 27)
  «io_csr_pmm_mseccfg» := BitVec.ofNat _ (word >>> 29)
  «io_csr_pmm_senvcfg» := BitVec.ofNat _ (word >>> 31)
  «io_csr_priv_dmode» := BitVec.ofNat _ (word >>> 33)
  «io_csr_priv_fenceVirt» := BitVec.ofNat _ (word >>> 35)
  «io_csr_priv_imode» := BitVec.ofNat _ (word >>> 36)
  «io_csr_priv_mxr» := BitVec.ofNat _ (word >>> 38)
  «io_csr_priv_spvp» := BitVec.ofNat _ (word >>> 39)
  «io_csr_priv_sum» := BitVec.ofNat _ (word >>> 40)
  «io_csr_priv_virt» := BitVec.ofNat _ (word >>> 41)
  «io_csr_priv_virt_changed» := BitVec.ofNat _ (word >>> 42)
  «io_csr_priv_vmxr» := BitVec.ofNat _ (word >>> 43)
  «io_csr_priv_vsum» := BitVec.ofNat _ (word >>> 44)
  «io_csr_satp_asid» := BitVec.ofNat _ (word >>> 45)
  «io_csr_satp_changed» := BitVec.ofNat _ (word >>> 61)
  «io_csr_satp_mode» := BitVec.ofNat _ (word >>> 62)
  «io_csr_vsatp_asid» := BitVec.ofNat _ (word >>> 66)
  «io_csr_vsatp_changed» := BitVec.ofNat _ (word >>> 82)
  «io_csr_vsatp_mode» := BitVec.ofNat _ (word >>> 83)
  «io_ptw_resp_bits_getGpa» := BitVec.ofNat _ (word >>> 87)
  «io_ptw_resp_bits_s1_addr_low» := BitVec.ofNat _ (word >>> 88)
  «io_ptw_resp_bits_s1_af» := BitVec.ofNat _ (word >>> 91)
  «io_ptw_resp_bits_s1_entry_asid» := BitVec.ofNat _ (word >>> 92)
  «io_ptw_resp_bits_s1_entry_level» := BitVec.ofNat _ (word >>> 108)
  «io_ptw_resp_bits_s1_entry_n» := BitVec.ofNat _ (word >>> 110)
  «io_ptw_resp_bits_s1_entry_pbmt» := BitVec.ofNat _ (word >>> 111)
  «io_ptw_resp_bits_s1_entry_perm_a» := BitVec.ofNat _ (word >>> 113)
  «io_ptw_resp_bits_s1_entry_perm_d» := BitVec.ofNat _ (word >>> 114)
  «io_ptw_resp_bits_s1_entry_perm_g» := BitVec.ofNat _ (word >>> 115)
  «io_ptw_resp_bits_s1_entry_perm_r» := BitVec.ofNat _ (word >>> 116)
  «io_ptw_resp_bits_s1_entry_perm_u» := BitVec.ofNat _ (word >>> 117)
  «io_ptw_resp_bits_s1_entry_perm_w» := BitVec.ofNat _ (word >>> 118)
  «io_ptw_resp_bits_s1_entry_perm_x» := BitVec.ofNat _ (word >>> 119)
  «io_ptw_resp_bits_s1_entry_ppn» := BitVec.ofNat _ (word >>> 120)
  «io_ptw_resp_bits_s1_entry_tag» := BitVec.ofNat _ (word >>> 161)
  «io_ptw_resp_bits_s1_entry_v» := BitVec.ofNat _ (word >>> 196)
  «io_ptw_resp_bits_s1_entry_vmid» := BitVec.ofNat _ (word >>> 197)
  «io_ptw_resp_bits_s1_pf» := BitVec.ofNat _ (word >>> 211)
  «io_ptw_resp_bits_s1_ppn_low_0» := BitVec.ofNat _ (word >>> 212)
  «io_ptw_resp_bits_s1_ppn_low_1» := BitVec.ofNat _ (word >>> 215)
  «io_ptw_resp_bits_s1_ppn_low_2» := BitVec.ofNat _ (word >>> 218)
  «io_ptw_resp_bits_s1_ppn_low_3» := BitVec.ofNat _ (word >>> 221)
  «io_ptw_resp_bits_s1_ppn_low_4» := BitVec.ofNat _ (word >>> 224)
  «io_ptw_resp_bits_s1_ppn_low_5» := BitVec.ofNat _ (word >>> 227)
  «io_ptw_resp_bits_s1_ppn_low_6» := BitVec.ofNat _ (word >>> 230)
  «io_ptw_resp_bits_s1_ppn_low_7» := BitVec.ofNat _ (word >>> 233)
  «io_ptw_resp_bits_s1_pteidx_0» := BitVec.ofNat _ (word >>> 236)
  «io_ptw_resp_bits_s1_pteidx_1» := BitVec.ofNat _ (word >>> 237)
  «io_ptw_resp_bits_s1_pteidx_2» := BitVec.ofNat _ (word >>> 238)
  «io_ptw_resp_bits_s1_pteidx_3» := BitVec.ofNat _ (word >>> 239)
  «io_ptw_resp_bits_s1_pteidx_4» := BitVec.ofNat _ (word >>> 240)
  «io_ptw_resp_bits_s1_pteidx_5» := BitVec.ofNat _ (word >>> 241)
  «io_ptw_resp_bits_s1_pteidx_6» := BitVec.ofNat _ (word >>> 242)
  «io_ptw_resp_bits_s1_pteidx_7» := BitVec.ofNat _ (word >>> 243)
  «io_ptw_resp_bits_s1_valididx_0» := BitVec.ofNat _ (word >>> 244)
  «io_ptw_resp_bits_s1_valididx_1» := BitVec.ofNat _ (word >>> 245)
  «io_ptw_resp_bits_s1_valididx_2» := BitVec.ofNat _ (word >>> 246)
  «io_ptw_resp_bits_s1_valididx_3» := BitVec.ofNat _ (word >>> 247)
  «io_ptw_resp_bits_s1_valididx_4» := BitVec.ofNat _ (word >>> 248)
  «io_ptw_resp_bits_s1_valididx_5» := BitVec.ofNat _ (word >>> 249)
  «io_ptw_resp_bits_s1_valididx_6» := BitVec.ofNat _ (word >>> 250)
  «io_ptw_resp_bits_s1_valididx_7» := BitVec.ofNat _ (word >>> 251)
  «io_ptw_resp_bits_s2_entry_level» := BitVec.ofNat _ (word >>> 252)
  «io_ptw_resp_bits_s2_entry_n» := BitVec.ofNat _ (word >>> 254)
  «io_ptw_resp_bits_s2_entry_pbmt» := BitVec.ofNat _ (word >>> 255)
  «io_ptw_resp_bits_s2_entry_perm_a» := BitVec.ofNat _ (word >>> 257)
  «io_ptw_resp_bits_s2_entry_perm_d» := BitVec.ofNat _ (word >>> 258)
  «io_ptw_resp_bits_s2_entry_perm_r» := BitVec.ofNat _ (word >>> 259)
  «io_ptw_resp_bits_s2_entry_perm_w» := BitVec.ofNat _ (word >>> 260)
  «io_ptw_resp_bits_s2_entry_perm_x» := BitVec.ofNat _ (word >>> 261)
  «io_ptw_resp_bits_s2_entry_ppn» := BitVec.ofNat _ (word >>> 262)
  «io_ptw_resp_bits_s2_entry_tag» := BitVec.ofNat _ (word >>> 300)
  «io_ptw_resp_bits_s2_entry_vmid» := BitVec.ofNat _ (word >>> 338)
  «io_ptw_resp_bits_s2_gaf» := BitVec.ofNat _ (word >>> 352)
  «io_ptw_resp_bits_s2_gpf» := BitVec.ofNat _ (word >>> 353)
  «io_ptw_resp_bits_s2xlate» := BitVec.ofNat _ (word >>> 354)
  «io_ptw_resp_valid» := BitVec.ofNat _ (word >>> 356)
  «io_redirect_bits_level» := BitVec.ofNat _ (word >>> 357)
  «io_redirect_bits_robIdx_flag» := BitVec.ofNat _ (word >>> 358)
  «io_redirect_bits_robIdx_isFormer» := BitVec.ofNat _ (word >>> 359)
  «io_redirect_bits_robIdx_value» := BitVec.ofNat _ (word >>> 360)
  «io_redirect_valid» := BitVec.ofNat _ (word >>> 368)
  «io_requestor_0_req_bits_checkfullva» := BitVec.ofNat _ (word >>> 369)
  «io_requestor_0_req_bits_cmd» := BitVec.ofNat _ (word >>> 370)
  «io_requestor_0_req_bits_debug_robIdx_flag» := BitVec.ofNat _ (word >>> 373)
  «io_requestor_0_req_bits_debug_robIdx_isFormer» := BitVec.ofNat _ (word >>> 374)
  «io_requestor_0_req_bits_debug_robIdx_value» := BitVec.ofNat _ (word >>> 375)
  «io_requestor_0_req_bits_fullva» := BitVec.ofNat _ (word >>> 383)
  «io_requestor_0_req_bits_hyperinst» := BitVec.ofNat _ (word >>> 447)
  «io_requestor_0_req_bits_isPrefetch» := BitVec.ofNat _ (word >>> 448)
  «io_requestor_0_req_bits_vaddr» := BitVec.ofNat _ (word >>> 449)
  «io_requestor_0_req_kill» := BitVec.ofNat _ (word >>> 499)
  «io_requestor_0_req_valid» := BitVec.ofNat _ (word >>> 500)
  «io_requestor_1_req_bits_checkfullva» := BitVec.ofNat _ (word >>> 501)
  «io_requestor_1_req_bits_cmd» := BitVec.ofNat _ (word >>> 502)
  «io_requestor_1_req_bits_debug_robIdx_flag» := BitVec.ofNat _ (word >>> 505)
  «io_requestor_1_req_bits_debug_robIdx_isFormer» := BitVec.ofNat _ (word >>> 506)
  «io_requestor_1_req_bits_debug_robIdx_value» := BitVec.ofNat _ (word >>> 507)
  «io_requestor_1_req_bits_fullva» := BitVec.ofNat _ (word >>> 515)
  «io_requestor_1_req_bits_hyperinst» := BitVec.ofNat _ (word >>> 579)
  «io_requestor_1_req_bits_isPrefetch» := BitVec.ofNat _ (word >>> 580)
  «io_requestor_1_req_bits_vaddr» := BitVec.ofNat _ (word >>> 581)
  «io_requestor_1_req_kill» := BitVec.ofNat _ (word >>> 631)
  «io_requestor_1_req_valid» := BitVec.ofNat _ (word >>> 632)
  «io_robPendingPtr_flag» := BitVec.ofNat _ (word >>> 633)
  «io_robPendingPtr_isFormer» := BitVec.ofNat _ (word >>> 634)
  «io_robPendingPtr_value» := BitVec.ofNat _ (word >>> 635)
  «io_sfence_bits_addr» := BitVec.ofNat _ (word >>> 643)
  «io_sfence_bits_hg» := BitVec.ofNat _ (word >>> 693)
  «io_sfence_bits_hv» := BitVec.ofNat _ (word >>> 694)
  «io_sfence_bits_id» := BitVec.ofNat _ (word >>> 695)
  «io_sfence_bits_rs1» := BitVec.ofNat _ (word >>> 711)
  «io_sfence_bits_rs2» := BitVec.ofNat _ (word >>> 712)
  «io_sfence_valid» := BitVec.ofNat _ (word >>> 713)
  «reset» := BitVec.ofNat _ (word >>> 714)
}
def inputJson (value : Model.Inputs) : Json := Json.mkObj [("io_csr_hgatp_changed", bitsJson value.«io_csr_hgatp_changed».toNat), ("io_csr_hgatp_mode", bitsJson value.«io_csr_hgatp_mode».toNat), ("io_csr_hgatp_vmid", bitsJson value.«io_csr_hgatp_vmid».toNat), ("io_csr_mbmc_BME", bitsJson value.«io_csr_mbmc_BME».toNat), ("io_csr_mbmc_CMODE", bitsJson value.«io_csr_mbmc_CMODE».toNat), ("io_csr_pmm_henvcfg", bitsJson value.«io_csr_pmm_henvcfg».toNat), ("io_csr_pmm_hstatus", bitsJson value.«io_csr_pmm_hstatus».toNat), ("io_csr_pmm_menvcfg", bitsJson value.«io_csr_pmm_menvcfg».toNat), ("io_csr_pmm_mseccfg", bitsJson value.«io_csr_pmm_mseccfg».toNat), ("io_csr_pmm_senvcfg", bitsJson value.«io_csr_pmm_senvcfg».toNat), ("io_csr_priv_dmode", bitsJson value.«io_csr_priv_dmode».toNat), ("io_csr_priv_fenceVirt", bitsJson value.«io_csr_priv_fenceVirt».toNat), ("io_csr_priv_imode", bitsJson value.«io_csr_priv_imode».toNat), ("io_csr_priv_mxr", bitsJson value.«io_csr_priv_mxr».toNat), ("io_csr_priv_spvp", bitsJson value.«io_csr_priv_spvp».toNat), ("io_csr_priv_sum", bitsJson value.«io_csr_priv_sum».toNat), ("io_csr_priv_virt", bitsJson value.«io_csr_priv_virt».toNat), ("io_csr_priv_virt_changed", bitsJson value.«io_csr_priv_virt_changed».toNat), ("io_csr_priv_vmxr", bitsJson value.«io_csr_priv_vmxr».toNat), ("io_csr_priv_vsum", bitsJson value.«io_csr_priv_vsum».toNat), ("io_csr_satp_asid", bitsJson value.«io_csr_satp_asid».toNat), ("io_csr_satp_changed", bitsJson value.«io_csr_satp_changed».toNat), ("io_csr_satp_mode", bitsJson value.«io_csr_satp_mode».toNat), ("io_csr_vsatp_asid", bitsJson value.«io_csr_vsatp_asid».toNat), ("io_csr_vsatp_changed", bitsJson value.«io_csr_vsatp_changed».toNat), ("io_csr_vsatp_mode", bitsJson value.«io_csr_vsatp_mode».toNat), ("io_ptw_resp_bits_getGpa", bitsJson value.«io_ptw_resp_bits_getGpa».toNat), ("io_ptw_resp_bits_s1_addr_low", bitsJson value.«io_ptw_resp_bits_s1_addr_low».toNat), ("io_ptw_resp_bits_s1_af", bitsJson value.«io_ptw_resp_bits_s1_af».toNat), ("io_ptw_resp_bits_s1_entry_asid", bitsJson value.«io_ptw_resp_bits_s1_entry_asid».toNat), ("io_ptw_resp_bits_s1_entry_level", bitsJson value.«io_ptw_resp_bits_s1_entry_level».toNat), ("io_ptw_resp_bits_s1_entry_n", bitsJson value.«io_ptw_resp_bits_s1_entry_n».toNat), ("io_ptw_resp_bits_s1_entry_pbmt", bitsJson value.«io_ptw_resp_bits_s1_entry_pbmt».toNat), ("io_ptw_resp_bits_s1_entry_perm_a", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_a».toNat), ("io_ptw_resp_bits_s1_entry_perm_d", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_d».toNat), ("io_ptw_resp_bits_s1_entry_perm_g", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_g».toNat), ("io_ptw_resp_bits_s1_entry_perm_r", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_r».toNat), ("io_ptw_resp_bits_s1_entry_perm_u", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_u».toNat), ("io_ptw_resp_bits_s1_entry_perm_w", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_w».toNat), ("io_ptw_resp_bits_s1_entry_perm_x", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_x».toNat), ("io_ptw_resp_bits_s1_entry_ppn", bitsJson value.«io_ptw_resp_bits_s1_entry_ppn».toNat), ("io_ptw_resp_bits_s1_entry_tag", bitsJson value.«io_ptw_resp_bits_s1_entry_tag».toNat), ("io_ptw_resp_bits_s1_entry_v", bitsJson value.«io_ptw_resp_bits_s1_entry_v».toNat), ("io_ptw_resp_bits_s1_entry_vmid", bitsJson value.«io_ptw_resp_bits_s1_entry_vmid».toNat), ("io_ptw_resp_bits_s1_pf", bitsJson value.«io_ptw_resp_bits_s1_pf».toNat), ("io_ptw_resp_bits_s1_ppn_low_0", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_0».toNat), ("io_ptw_resp_bits_s1_ppn_low_1", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_1».toNat), ("io_ptw_resp_bits_s1_ppn_low_2", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_2».toNat), ("io_ptw_resp_bits_s1_ppn_low_3", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_3».toNat), ("io_ptw_resp_bits_s1_ppn_low_4", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_4».toNat), ("io_ptw_resp_bits_s1_ppn_low_5", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_5».toNat), ("io_ptw_resp_bits_s1_ppn_low_6", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_6».toNat), ("io_ptw_resp_bits_s1_ppn_low_7", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_7».toNat), ("io_ptw_resp_bits_s1_pteidx_0", bitsJson value.«io_ptw_resp_bits_s1_pteidx_0».toNat), ("io_ptw_resp_bits_s1_pteidx_1", bitsJson value.«io_ptw_resp_bits_s1_pteidx_1».toNat), ("io_ptw_resp_bits_s1_pteidx_2", bitsJson value.«io_ptw_resp_bits_s1_pteidx_2».toNat), ("io_ptw_resp_bits_s1_pteidx_3", bitsJson value.«io_ptw_resp_bits_s1_pteidx_3».toNat), ("io_ptw_resp_bits_s1_pteidx_4", bitsJson value.«io_ptw_resp_bits_s1_pteidx_4».toNat), ("io_ptw_resp_bits_s1_pteidx_5", bitsJson value.«io_ptw_resp_bits_s1_pteidx_5».toNat), ("io_ptw_resp_bits_s1_pteidx_6", bitsJson value.«io_ptw_resp_bits_s1_pteidx_6».toNat), ("io_ptw_resp_bits_s1_pteidx_7", bitsJson value.«io_ptw_resp_bits_s1_pteidx_7».toNat), ("io_ptw_resp_bits_s1_valididx_0", bitsJson value.«io_ptw_resp_bits_s1_valididx_0».toNat), ("io_ptw_resp_bits_s1_valididx_1", bitsJson value.«io_ptw_resp_bits_s1_valididx_1».toNat), ("io_ptw_resp_bits_s1_valididx_2", bitsJson value.«io_ptw_resp_bits_s1_valididx_2».toNat), ("io_ptw_resp_bits_s1_valididx_3", bitsJson value.«io_ptw_resp_bits_s1_valididx_3».toNat), ("io_ptw_resp_bits_s1_valididx_4", bitsJson value.«io_ptw_resp_bits_s1_valididx_4».toNat), ("io_ptw_resp_bits_s1_valididx_5", bitsJson value.«io_ptw_resp_bits_s1_valididx_5».toNat), ("io_ptw_resp_bits_s1_valididx_6", bitsJson value.«io_ptw_resp_bits_s1_valididx_6».toNat), ("io_ptw_resp_bits_s1_valididx_7", bitsJson value.«io_ptw_resp_bits_s1_valididx_7».toNat), ("io_ptw_resp_bits_s2_entry_level", bitsJson value.«io_ptw_resp_bits_s2_entry_level».toNat), ("io_ptw_resp_bits_s2_entry_n", bitsJson value.«io_ptw_resp_bits_s2_entry_n».toNat), ("io_ptw_resp_bits_s2_entry_pbmt", bitsJson value.«io_ptw_resp_bits_s2_entry_pbmt».toNat), ("io_ptw_resp_bits_s2_entry_perm_a", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_a».toNat), ("io_ptw_resp_bits_s2_entry_perm_d", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_d».toNat), ("io_ptw_resp_bits_s2_entry_perm_r", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_r».toNat), ("io_ptw_resp_bits_s2_entry_perm_w", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_w».toNat), ("io_ptw_resp_bits_s2_entry_perm_x", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_x».toNat), ("io_ptw_resp_bits_s2_entry_ppn", bitsJson value.«io_ptw_resp_bits_s2_entry_ppn».toNat), ("io_ptw_resp_bits_s2_entry_tag", bitsJson value.«io_ptw_resp_bits_s2_entry_tag».toNat), ("io_ptw_resp_bits_s2_entry_vmid", bitsJson value.«io_ptw_resp_bits_s2_entry_vmid».toNat), ("io_ptw_resp_bits_s2_gaf", bitsJson value.«io_ptw_resp_bits_s2_gaf».toNat), ("io_ptw_resp_bits_s2_gpf", bitsJson value.«io_ptw_resp_bits_s2_gpf».toNat), ("io_ptw_resp_bits_s2xlate", bitsJson value.«io_ptw_resp_bits_s2xlate».toNat), ("io_ptw_resp_valid", bitsJson value.«io_ptw_resp_valid».toNat), ("io_redirect_bits_level", bitsJson value.«io_redirect_bits_level».toNat), ("io_redirect_bits_robIdx_flag", bitsJson value.«io_redirect_bits_robIdx_flag».toNat), ("io_redirect_bits_robIdx_isFormer", bitsJson value.«io_redirect_bits_robIdx_isFormer».toNat), ("io_redirect_bits_robIdx_value", bitsJson value.«io_redirect_bits_robIdx_value».toNat), ("io_redirect_valid", bitsJson value.«io_redirect_valid».toNat), ("io_requestor_0_req_bits_checkfullva", bitsJson value.«io_requestor_0_req_bits_checkfullva».toNat), ("io_requestor_0_req_bits_cmd", bitsJson value.«io_requestor_0_req_bits_cmd».toNat), ("io_requestor_0_req_bits_debug_robIdx_flag", bitsJson value.«io_requestor_0_req_bits_debug_robIdx_flag».toNat), ("io_requestor_0_req_bits_debug_robIdx_isFormer", bitsJson value.«io_requestor_0_req_bits_debug_robIdx_isFormer».toNat), ("io_requestor_0_req_bits_debug_robIdx_value", bitsJson value.«io_requestor_0_req_bits_debug_robIdx_value».toNat), ("io_requestor_0_req_bits_fullva", bitsJson value.«io_requestor_0_req_bits_fullva».toNat), ("io_requestor_0_req_bits_hyperinst", bitsJson value.«io_requestor_0_req_bits_hyperinst».toNat), ("io_requestor_0_req_bits_isPrefetch", bitsJson value.«io_requestor_0_req_bits_isPrefetch».toNat), ("io_requestor_0_req_bits_vaddr", bitsJson value.«io_requestor_0_req_bits_vaddr».toNat), ("io_requestor_0_req_kill", bitsJson value.«io_requestor_0_req_kill».toNat), ("io_requestor_0_req_valid", bitsJson value.«io_requestor_0_req_valid».toNat), ("io_requestor_1_req_bits_checkfullva", bitsJson value.«io_requestor_1_req_bits_checkfullva».toNat), ("io_requestor_1_req_bits_cmd", bitsJson value.«io_requestor_1_req_bits_cmd».toNat), ("io_requestor_1_req_bits_debug_robIdx_flag", bitsJson value.«io_requestor_1_req_bits_debug_robIdx_flag».toNat), ("io_requestor_1_req_bits_debug_robIdx_isFormer", bitsJson value.«io_requestor_1_req_bits_debug_robIdx_isFormer».toNat), ("io_requestor_1_req_bits_debug_robIdx_value", bitsJson value.«io_requestor_1_req_bits_debug_robIdx_value».toNat), ("io_requestor_1_req_bits_fullva", bitsJson value.«io_requestor_1_req_bits_fullva».toNat), ("io_requestor_1_req_bits_hyperinst", bitsJson value.«io_requestor_1_req_bits_hyperinst».toNat), ("io_requestor_1_req_bits_isPrefetch", bitsJson value.«io_requestor_1_req_bits_isPrefetch».toNat), ("io_requestor_1_req_bits_vaddr", bitsJson value.«io_requestor_1_req_bits_vaddr».toNat), ("io_requestor_1_req_kill", bitsJson value.«io_requestor_1_req_kill».toNat), ("io_requestor_1_req_valid", bitsJson value.«io_requestor_1_req_valid».toNat), ("io_robPendingPtr_flag", bitsJson value.«io_robPendingPtr_flag».toNat), ("io_robPendingPtr_isFormer", bitsJson value.«io_robPendingPtr_isFormer».toNat), ("io_robPendingPtr_value", bitsJson value.«io_robPendingPtr_value».toNat), ("io_sfence_bits_addr", bitsJson value.«io_sfence_bits_addr».toNat), ("io_sfence_bits_hg", bitsJson value.«io_sfence_bits_hg».toNat), ("io_sfence_bits_hv", bitsJson value.«io_sfence_bits_hv».toNat), ("io_sfence_bits_id", bitsJson value.«io_sfence_bits_id».toNat), ("io_sfence_bits_rs1", bitsJson value.«io_sfence_bits_rs1».toNat), ("io_sfence_bits_rs2", bitsJson value.«io_sfence_bits_rs2».toNat), ("io_sfence_valid", bitsJson value.«io_sfence_valid».toNat), ("reset", bitsJson value.«reset».toNat)]
def outputJson (_value : Model.Outputs) : Json := Json.mkObj []

def traceFromWord (cycles word : Nat) : Trace :=
  ⟨initialFromWord word,
   (List.range cycles).map (fun n => inputFromWord (word >>> (freeInitialBits + n * inputWidth)))⟩

def readWord (text : String) : Nat :=
  text.toList.foldl (fun value digit =>
    let code := digit.toNat
    value * 16 + (if code < 97 then code - 48 else code - 87)) 0

structure Goal where
  index : Nat
  event : RTL2Lean.Event

def describe (trace : Trace) (frames : List Model.Frame) (cycle : Nat) : Json :=
  Json.mkObj [
    ("cycle", toJson cycle),
    ("initial", bitsJson trace.initial.toNat),
    ("registers", bitsJson (Model.initialState trace.initial).regs.toNat),
    ("trace", toJson (((trace.inputs.zip frames).take (cycle + 1)).map fun (input, frame) =>
      Json.mkObj [("inputs", inputJson input), ("outputs", outputJson frame.outputs)]))]

def Trace.matches (trace : Trace) (cycle : Nat) (record : String) : Bool :=
  match Json.parse record with
  | .ok expected => describe trace trace.admissibleFrames cycle == expected
  | .error _ => false

def search (goals : List Goal) (cycles : Nat) (words : List Nat) : Json := Id.run do
  let mut remaining := goals
  let mut findings : List Json := []
  let mut tested := 0
  let mut admissible := 0
  for word in words do
    if remaining.isEmpty then break
    let trace := traceFromWord cycles word
    let frames := trace.admissibleFrames
    tested := tested + 1
    if !frames.isEmpty then admissible := admissible + 1
    let mut pending := []
    for goal in remaining do
      match frames.findIdx? (fun frame => frame.events[goal.index]? == some goal.event) with
      | some cycle =>
        findings := Json.mkObj [("index", toJson goal.index), ("witness", describe trace frames cycle)] :: findings
      | none => pending := goal :: pending
    remaining := pending.reverse
  return Json.mkObj [("tested", toJson tested), ("admissible", toJson admissible),
                     ("findings", toJson findings.reverse)]

-- A passing assertion case must reach its enable within an admissible prefix.
-- A prefix with an earlier failure of that assertion cannot supply a pass.
def firstPassingAssertion (frames : List Model.Frame) (index : Nat) : Option Nat :=
  (frames.takeWhile (fun frame => frame.events[index]? != some .failed)).findIdx?
    (fun frame => frame.enabledAssertions[index]? == some true)

def Trace.passes (trace : Trace) (index cycle : Nat) : Bool :=
  firstPassingAssertion trace.admissibleFrames index == some cycle

def testSamples (goals : List (Nat × Bool)) (cycles : Nat) (words : List Nat) : Json := Id.run do
  let mut remaining := goals
  let mut findings : List Json := []
  let mut tested := 0
  let mut admissible := 0
  for word in words do
    if remaining.isEmpty then break
    let trace := traceFromWord cycles (word <<< freeInitialBits)
    let frames := trace.admissibleFrames
    tested := tested + 1
    if !frames.isEmpty then admissible := admissible + 1
    let mut pending := []
    for (index, cover) in remaining do
      let event := if cover then frames.findIdx? (fun frame => frame.events[index]? == some .hit)
        else firstPassingAssertion frames index
      match event with
      | some cycle =>
        findings := Json.mkObj [("index", toJson index), ("witness", describe trace frames cycle)] :: findings
      | none => pending := (index, cover) :: pending
    remaining := pending.reverse
  return Json.mkObj [("tested", toJson tested), ("admissible", toJson admissible),
                     ("findings", toJson findings.reverse)]

end Verification
