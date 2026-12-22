import «PTWFilter»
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
  initial : BitVec 670 := 0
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

def inputWidth : Nat := 366
def freeInitialBits : Nat := 670
def initialFromWord (word : Nat) : BitVec 670 := BitVec.ofNat _ (word)
def inputFromWord (word : Nat) : Model.Inputs := {
  «io_csr_hgatp_changed» := BitVec.ofNat _ (word >>> 0)
  «io_csr_hgatp_vmid» := BitVec.ofNat _ (word >>> 1)
  «io_csr_priv_virt_changed» := BitVec.ofNat _ (word >>> 17)
  «io_csr_satp_asid» := BitVec.ofNat _ (word >>> 18)
  «io_csr_satp_changed» := BitVec.ofNat _ (word >>> 34)
  «io_csr_vsatp_asid» := BitVec.ofNat _ (word >>> 35)
  «io_csr_vsatp_changed» := BitVec.ofNat _ (word >>> 51)
  «io_ptw_req_0_ready» := BitVec.ofNat _ (word >>> 52)
  «io_ptw_resp_bits_s1_addr_low» := BitVec.ofNat _ (word >>> 53)
  «io_ptw_resp_bits_s1_af» := BitVec.ofNat _ (word >>> 56)
  «io_ptw_resp_bits_s1_entry_asid» := BitVec.ofNat _ (word >>> 57)
  «io_ptw_resp_bits_s1_entry_level» := BitVec.ofNat _ (word >>> 73)
  «io_ptw_resp_bits_s1_entry_n» := BitVec.ofNat _ (word >>> 75)
  «io_ptw_resp_bits_s1_entry_pbmt» := BitVec.ofNat _ (word >>> 76)
  «io_ptw_resp_bits_s1_entry_perm_a» := BitVec.ofNat _ (word >>> 78)
  «io_ptw_resp_bits_s1_entry_perm_d» := BitVec.ofNat _ (word >>> 79)
  «io_ptw_resp_bits_s1_entry_perm_g» := BitVec.ofNat _ (word >>> 80)
  «io_ptw_resp_bits_s1_entry_perm_r» := BitVec.ofNat _ (word >>> 81)
  «io_ptw_resp_bits_s1_entry_perm_u» := BitVec.ofNat _ (word >>> 82)
  «io_ptw_resp_bits_s1_entry_perm_w» := BitVec.ofNat _ (word >>> 83)
  «io_ptw_resp_bits_s1_entry_perm_x» := BitVec.ofNat _ (word >>> 84)
  «io_ptw_resp_bits_s1_entry_ppn» := BitVec.ofNat _ (word >>> 85)
  «io_ptw_resp_bits_s1_entry_tag» := BitVec.ofNat _ (word >>> 126)
  «io_ptw_resp_bits_s1_entry_v» := BitVec.ofNat _ (word >>> 161)
  «io_ptw_resp_bits_s1_entry_vmid» := BitVec.ofNat _ (word >>> 162)
  «io_ptw_resp_bits_s1_pf» := BitVec.ofNat _ (word >>> 176)
  «io_ptw_resp_bits_s1_ppn_low_0» := BitVec.ofNat _ (word >>> 177)
  «io_ptw_resp_bits_s1_ppn_low_1» := BitVec.ofNat _ (word >>> 180)
  «io_ptw_resp_bits_s1_ppn_low_2» := BitVec.ofNat _ (word >>> 183)
  «io_ptw_resp_bits_s1_ppn_low_3» := BitVec.ofNat _ (word >>> 186)
  «io_ptw_resp_bits_s1_ppn_low_4» := BitVec.ofNat _ (word >>> 189)
  «io_ptw_resp_bits_s1_ppn_low_5» := BitVec.ofNat _ (word >>> 192)
  «io_ptw_resp_bits_s1_ppn_low_6» := BitVec.ofNat _ (word >>> 195)
  «io_ptw_resp_bits_s1_ppn_low_7» := BitVec.ofNat _ (word >>> 198)
  «io_ptw_resp_bits_s1_pteidx_0» := BitVec.ofNat _ (word >>> 201)
  «io_ptw_resp_bits_s1_pteidx_1» := BitVec.ofNat _ (word >>> 202)
  «io_ptw_resp_bits_s1_pteidx_2» := BitVec.ofNat _ (word >>> 203)
  «io_ptw_resp_bits_s1_pteidx_3» := BitVec.ofNat _ (word >>> 204)
  «io_ptw_resp_bits_s1_pteidx_4» := BitVec.ofNat _ (word >>> 205)
  «io_ptw_resp_bits_s1_pteidx_5» := BitVec.ofNat _ (word >>> 206)
  «io_ptw_resp_bits_s1_pteidx_6» := BitVec.ofNat _ (word >>> 207)
  «io_ptw_resp_bits_s1_pteidx_7» := BitVec.ofNat _ (word >>> 208)
  «io_ptw_resp_bits_s1_valididx_0» := BitVec.ofNat _ (word >>> 209)
  «io_ptw_resp_bits_s1_valididx_1» := BitVec.ofNat _ (word >>> 210)
  «io_ptw_resp_bits_s1_valididx_2» := BitVec.ofNat _ (word >>> 211)
  «io_ptw_resp_bits_s1_valididx_3» := BitVec.ofNat _ (word >>> 212)
  «io_ptw_resp_bits_s1_valididx_4» := BitVec.ofNat _ (word >>> 213)
  «io_ptw_resp_bits_s1_valididx_5» := BitVec.ofNat _ (word >>> 214)
  «io_ptw_resp_bits_s1_valididx_6» := BitVec.ofNat _ (word >>> 215)
  «io_ptw_resp_bits_s1_valididx_7» := BitVec.ofNat _ (word >>> 216)
  «io_ptw_resp_bits_s2_entry_level» := BitVec.ofNat _ (word >>> 217)
  «io_ptw_resp_bits_s2_entry_n» := BitVec.ofNat _ (word >>> 219)
  «io_ptw_resp_bits_s2_entry_pbmt» := BitVec.ofNat _ (word >>> 220)
  «io_ptw_resp_bits_s2_entry_perm_a» := BitVec.ofNat _ (word >>> 222)
  «io_ptw_resp_bits_s2_entry_perm_d» := BitVec.ofNat _ (word >>> 223)
  «io_ptw_resp_bits_s2_entry_perm_r» := BitVec.ofNat _ (word >>> 224)
  «io_ptw_resp_bits_s2_entry_perm_w» := BitVec.ofNat _ (word >>> 225)
  «io_ptw_resp_bits_s2_entry_perm_x» := BitVec.ofNat _ (word >>> 226)
  «io_ptw_resp_bits_s2_entry_ppn» := BitVec.ofNat _ (word >>> 227)
  «io_ptw_resp_bits_s2_entry_tag» := BitVec.ofNat _ (word >>> 265)
  «io_ptw_resp_bits_s2_entry_vmid» := BitVec.ofNat _ (word >>> 303)
  «io_ptw_resp_bits_s2_gaf» := BitVec.ofNat _ (word >>> 317)
  «io_ptw_resp_bits_s2_gpf» := BitVec.ofNat _ (word >>> 318)
  «io_ptw_resp_bits_s2xlate» := BitVec.ofNat _ (word >>> 319)
  «io_ptw_resp_valid» := BitVec.ofNat _ (word >>> 321)
  «io_sfence_valid» := BitVec.ofNat _ (word >>> 322)
  «io_tlb_req_0_bits_getGpa» := BitVec.ofNat _ (word >>> 323)
  «io_tlb_req_0_bits_s2xlate» := BitVec.ofNat _ (word >>> 324)
  «io_tlb_req_0_bits_vpn» := BitVec.ofNat _ (word >>> 326)
  «io_tlb_req_0_valid» := BitVec.ofNat _ (word >>> 364)
  «reset» := BitVec.ofNat _ (word >>> 365)
}
def inputJson (value : Model.Inputs) : Json := Json.mkObj [("io_csr_hgatp_changed", bitsJson value.«io_csr_hgatp_changed».toNat), ("io_csr_hgatp_vmid", bitsJson value.«io_csr_hgatp_vmid».toNat), ("io_csr_priv_virt_changed", bitsJson value.«io_csr_priv_virt_changed».toNat), ("io_csr_satp_asid", bitsJson value.«io_csr_satp_asid».toNat), ("io_csr_satp_changed", bitsJson value.«io_csr_satp_changed».toNat), ("io_csr_vsatp_asid", bitsJson value.«io_csr_vsatp_asid».toNat), ("io_csr_vsatp_changed", bitsJson value.«io_csr_vsatp_changed».toNat), ("io_ptw_req_0_ready", bitsJson value.«io_ptw_req_0_ready».toNat), ("io_ptw_resp_bits_s1_addr_low", bitsJson value.«io_ptw_resp_bits_s1_addr_low».toNat), ("io_ptw_resp_bits_s1_af", bitsJson value.«io_ptw_resp_bits_s1_af».toNat), ("io_ptw_resp_bits_s1_entry_asid", bitsJson value.«io_ptw_resp_bits_s1_entry_asid».toNat), ("io_ptw_resp_bits_s1_entry_level", bitsJson value.«io_ptw_resp_bits_s1_entry_level».toNat), ("io_ptw_resp_bits_s1_entry_n", bitsJson value.«io_ptw_resp_bits_s1_entry_n».toNat), ("io_ptw_resp_bits_s1_entry_pbmt", bitsJson value.«io_ptw_resp_bits_s1_entry_pbmt».toNat), ("io_ptw_resp_bits_s1_entry_perm_a", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_a».toNat), ("io_ptw_resp_bits_s1_entry_perm_d", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_d».toNat), ("io_ptw_resp_bits_s1_entry_perm_g", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_g».toNat), ("io_ptw_resp_bits_s1_entry_perm_r", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_r».toNat), ("io_ptw_resp_bits_s1_entry_perm_u", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_u».toNat), ("io_ptw_resp_bits_s1_entry_perm_w", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_w».toNat), ("io_ptw_resp_bits_s1_entry_perm_x", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_x».toNat), ("io_ptw_resp_bits_s1_entry_ppn", bitsJson value.«io_ptw_resp_bits_s1_entry_ppn».toNat), ("io_ptw_resp_bits_s1_entry_tag", bitsJson value.«io_ptw_resp_bits_s1_entry_tag».toNat), ("io_ptw_resp_bits_s1_entry_v", bitsJson value.«io_ptw_resp_bits_s1_entry_v».toNat), ("io_ptw_resp_bits_s1_entry_vmid", bitsJson value.«io_ptw_resp_bits_s1_entry_vmid».toNat), ("io_ptw_resp_bits_s1_pf", bitsJson value.«io_ptw_resp_bits_s1_pf».toNat), ("io_ptw_resp_bits_s1_ppn_low_0", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_0».toNat), ("io_ptw_resp_bits_s1_ppn_low_1", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_1».toNat), ("io_ptw_resp_bits_s1_ppn_low_2", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_2».toNat), ("io_ptw_resp_bits_s1_ppn_low_3", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_3».toNat), ("io_ptw_resp_bits_s1_ppn_low_4", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_4».toNat), ("io_ptw_resp_bits_s1_ppn_low_5", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_5».toNat), ("io_ptw_resp_bits_s1_ppn_low_6", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_6».toNat), ("io_ptw_resp_bits_s1_ppn_low_7", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_7».toNat), ("io_ptw_resp_bits_s1_pteidx_0", bitsJson value.«io_ptw_resp_bits_s1_pteidx_0».toNat), ("io_ptw_resp_bits_s1_pteidx_1", bitsJson value.«io_ptw_resp_bits_s1_pteidx_1».toNat), ("io_ptw_resp_bits_s1_pteidx_2", bitsJson value.«io_ptw_resp_bits_s1_pteidx_2».toNat), ("io_ptw_resp_bits_s1_pteidx_3", bitsJson value.«io_ptw_resp_bits_s1_pteidx_3».toNat), ("io_ptw_resp_bits_s1_pteidx_4", bitsJson value.«io_ptw_resp_bits_s1_pteidx_4».toNat), ("io_ptw_resp_bits_s1_pteidx_5", bitsJson value.«io_ptw_resp_bits_s1_pteidx_5».toNat), ("io_ptw_resp_bits_s1_pteidx_6", bitsJson value.«io_ptw_resp_bits_s1_pteidx_6».toNat), ("io_ptw_resp_bits_s1_pteidx_7", bitsJson value.«io_ptw_resp_bits_s1_pteidx_7».toNat), ("io_ptw_resp_bits_s1_valididx_0", bitsJson value.«io_ptw_resp_bits_s1_valididx_0».toNat), ("io_ptw_resp_bits_s1_valididx_1", bitsJson value.«io_ptw_resp_bits_s1_valididx_1».toNat), ("io_ptw_resp_bits_s1_valididx_2", bitsJson value.«io_ptw_resp_bits_s1_valididx_2».toNat), ("io_ptw_resp_bits_s1_valididx_3", bitsJson value.«io_ptw_resp_bits_s1_valididx_3».toNat), ("io_ptw_resp_bits_s1_valididx_4", bitsJson value.«io_ptw_resp_bits_s1_valididx_4».toNat), ("io_ptw_resp_bits_s1_valididx_5", bitsJson value.«io_ptw_resp_bits_s1_valididx_5».toNat), ("io_ptw_resp_bits_s1_valididx_6", bitsJson value.«io_ptw_resp_bits_s1_valididx_6».toNat), ("io_ptw_resp_bits_s1_valididx_7", bitsJson value.«io_ptw_resp_bits_s1_valididx_7».toNat), ("io_ptw_resp_bits_s2_entry_level", bitsJson value.«io_ptw_resp_bits_s2_entry_level».toNat), ("io_ptw_resp_bits_s2_entry_n", bitsJson value.«io_ptw_resp_bits_s2_entry_n».toNat), ("io_ptw_resp_bits_s2_entry_pbmt", bitsJson value.«io_ptw_resp_bits_s2_entry_pbmt».toNat), ("io_ptw_resp_bits_s2_entry_perm_a", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_a».toNat), ("io_ptw_resp_bits_s2_entry_perm_d", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_d».toNat), ("io_ptw_resp_bits_s2_entry_perm_r", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_r».toNat), ("io_ptw_resp_bits_s2_entry_perm_w", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_w».toNat), ("io_ptw_resp_bits_s2_entry_perm_x", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_x».toNat), ("io_ptw_resp_bits_s2_entry_ppn", bitsJson value.«io_ptw_resp_bits_s2_entry_ppn».toNat), ("io_ptw_resp_bits_s2_entry_tag", bitsJson value.«io_ptw_resp_bits_s2_entry_tag».toNat), ("io_ptw_resp_bits_s2_entry_vmid", bitsJson value.«io_ptw_resp_bits_s2_entry_vmid».toNat), ("io_ptw_resp_bits_s2_gaf", bitsJson value.«io_ptw_resp_bits_s2_gaf».toNat), ("io_ptw_resp_bits_s2_gpf", bitsJson value.«io_ptw_resp_bits_s2_gpf».toNat), ("io_ptw_resp_bits_s2xlate", bitsJson value.«io_ptw_resp_bits_s2xlate».toNat), ("io_ptw_resp_valid", bitsJson value.«io_ptw_resp_valid».toNat), ("io_sfence_valid", bitsJson value.«io_sfence_valid».toNat), ("io_tlb_req_0_bits_getGpa", bitsJson value.«io_tlb_req_0_bits_getGpa».toNat), ("io_tlb_req_0_bits_s2xlate", bitsJson value.«io_tlb_req_0_bits_s2xlate».toNat), ("io_tlb_req_0_bits_vpn", bitsJson value.«io_tlb_req_0_bits_vpn».toNat), ("io_tlb_req_0_valid", bitsJson value.«io_tlb_req_0_valid».toNat), ("reset", bitsJson value.«reset».toNat)]
def outputJson (value : Model.Outputs) : Json := Json.mkObj [("io_ptw_req_0_bits_s2xlate", bitsJson value.«io_ptw_req_0_bits_s2xlate».toNat), ("io_ptw_req_0_bits_vpn", bitsJson value.«io_ptw_req_0_bits_vpn».toNat), ("io_ptw_req_0_valid", bitsJson value.«io_ptw_req_0_valid».toNat), ("io_tlb_req_0_ready", bitsJson value.«io_tlb_req_0_ready».toNat), ("io_tlb_resp_bits_data_getGpa", bitsJson value.«io_tlb_resp_bits_data_getGpa».toNat), ("io_tlb_resp_bits_data_s1_addr_low", bitsJson value.«io_tlb_resp_bits_data_s1_addr_low».toNat), ("io_tlb_resp_bits_data_s1_af", bitsJson value.«io_tlb_resp_bits_data_s1_af».toNat), ("io_tlb_resp_bits_data_s1_entry_asid", bitsJson value.«io_tlb_resp_bits_data_s1_entry_asid».toNat), ("io_tlb_resp_bits_data_s1_entry_level", bitsJson value.«io_tlb_resp_bits_data_s1_entry_level».toNat), ("io_tlb_resp_bits_data_s1_entry_n", bitsJson value.«io_tlb_resp_bits_data_s1_entry_n».toNat), ("io_tlb_resp_bits_data_s1_entry_pbmt", bitsJson value.«io_tlb_resp_bits_data_s1_entry_pbmt».toNat), ("io_tlb_resp_bits_data_s1_entry_perm_a", bitsJson value.«io_tlb_resp_bits_data_s1_entry_perm_a».toNat), ("io_tlb_resp_bits_data_s1_entry_perm_d", bitsJson value.«io_tlb_resp_bits_data_s1_entry_perm_d».toNat), ("io_tlb_resp_bits_data_s1_entry_perm_g", bitsJson value.«io_tlb_resp_bits_data_s1_entry_perm_g».toNat), ("io_tlb_resp_bits_data_s1_entry_perm_r", bitsJson value.«io_tlb_resp_bits_data_s1_entry_perm_r».toNat), ("io_tlb_resp_bits_data_s1_entry_perm_u", bitsJson value.«io_tlb_resp_bits_data_s1_entry_perm_u».toNat), ("io_tlb_resp_bits_data_s1_entry_perm_w", bitsJson value.«io_tlb_resp_bits_data_s1_entry_perm_w».toNat), ("io_tlb_resp_bits_data_s1_entry_perm_x", bitsJson value.«io_tlb_resp_bits_data_s1_entry_perm_x».toNat), ("io_tlb_resp_bits_data_s1_entry_ppn", bitsJson value.«io_tlb_resp_bits_data_s1_entry_ppn».toNat), ("io_tlb_resp_bits_data_s1_entry_tag", bitsJson value.«io_tlb_resp_bits_data_s1_entry_tag».toNat), ("io_tlb_resp_bits_data_s1_entry_v", bitsJson value.«io_tlb_resp_bits_data_s1_entry_v».toNat), ("io_tlb_resp_bits_data_s1_entry_vmid", bitsJson value.«io_tlb_resp_bits_data_s1_entry_vmid».toNat), ("io_tlb_resp_bits_data_s1_pf", bitsJson value.«io_tlb_resp_bits_data_s1_pf».toNat), ("io_tlb_resp_bits_data_s1_ppn_low_0", bitsJson value.«io_tlb_resp_bits_data_s1_ppn_low_0».toNat), ("io_tlb_resp_bits_data_s1_ppn_low_1", bitsJson value.«io_tlb_resp_bits_data_s1_ppn_low_1».toNat), ("io_tlb_resp_bits_data_s1_ppn_low_2", bitsJson value.«io_tlb_resp_bits_data_s1_ppn_low_2».toNat), ("io_tlb_resp_bits_data_s1_ppn_low_3", bitsJson value.«io_tlb_resp_bits_data_s1_ppn_low_3».toNat), ("io_tlb_resp_bits_data_s1_ppn_low_4", bitsJson value.«io_tlb_resp_bits_data_s1_ppn_low_4».toNat), ("io_tlb_resp_bits_data_s1_ppn_low_5", bitsJson value.«io_tlb_resp_bits_data_s1_ppn_low_5».toNat), ("io_tlb_resp_bits_data_s1_ppn_low_6", bitsJson value.«io_tlb_resp_bits_data_s1_ppn_low_6».toNat), ("io_tlb_resp_bits_data_s1_ppn_low_7", bitsJson value.«io_tlb_resp_bits_data_s1_ppn_low_7».toNat), ("io_tlb_resp_bits_data_s1_pteidx_0", bitsJson value.«io_tlb_resp_bits_data_s1_pteidx_0».toNat), ("io_tlb_resp_bits_data_s1_pteidx_1", bitsJson value.«io_tlb_resp_bits_data_s1_pteidx_1».toNat), ("io_tlb_resp_bits_data_s1_pteidx_2", bitsJson value.«io_tlb_resp_bits_data_s1_pteidx_2».toNat), ("io_tlb_resp_bits_data_s1_pteidx_3", bitsJson value.«io_tlb_resp_bits_data_s1_pteidx_3».toNat), ("io_tlb_resp_bits_data_s1_pteidx_4", bitsJson value.«io_tlb_resp_bits_data_s1_pteidx_4».toNat), ("io_tlb_resp_bits_data_s1_pteidx_5", bitsJson value.«io_tlb_resp_bits_data_s1_pteidx_5».toNat), ("io_tlb_resp_bits_data_s1_pteidx_6", bitsJson value.«io_tlb_resp_bits_data_s1_pteidx_6».toNat), ("io_tlb_resp_bits_data_s1_pteidx_7", bitsJson value.«io_tlb_resp_bits_data_s1_pteidx_7».toNat), ("io_tlb_resp_bits_data_s1_valididx_0", bitsJson value.«io_tlb_resp_bits_data_s1_valididx_0».toNat), ("io_tlb_resp_bits_data_s1_valididx_1", bitsJson value.«io_tlb_resp_bits_data_s1_valididx_1».toNat), ("io_tlb_resp_bits_data_s1_valididx_2", bitsJson value.«io_tlb_resp_bits_data_s1_valididx_2».toNat), ("io_tlb_resp_bits_data_s1_valididx_3", bitsJson value.«io_tlb_resp_bits_data_s1_valididx_3».toNat), ("io_tlb_resp_bits_data_s1_valididx_4", bitsJson value.«io_tlb_resp_bits_data_s1_valididx_4».toNat), ("io_tlb_resp_bits_data_s1_valididx_5", bitsJson value.«io_tlb_resp_bits_data_s1_valididx_5».toNat), ("io_tlb_resp_bits_data_s1_valididx_6", bitsJson value.«io_tlb_resp_bits_data_s1_valididx_6».toNat), ("io_tlb_resp_bits_data_s1_valididx_7", bitsJson value.«io_tlb_resp_bits_data_s1_valididx_7».toNat), ("io_tlb_resp_bits_data_s2_entry_level", bitsJson value.«io_tlb_resp_bits_data_s2_entry_level».toNat), ("io_tlb_resp_bits_data_s2_entry_n", bitsJson value.«io_tlb_resp_bits_data_s2_entry_n».toNat), ("io_tlb_resp_bits_data_s2_entry_pbmt", bitsJson value.«io_tlb_resp_bits_data_s2_entry_pbmt».toNat), ("io_tlb_resp_bits_data_s2_entry_perm_a", bitsJson value.«io_tlb_resp_bits_data_s2_entry_perm_a».toNat), ("io_tlb_resp_bits_data_s2_entry_perm_d", bitsJson value.«io_tlb_resp_bits_data_s2_entry_perm_d».toNat), ("io_tlb_resp_bits_data_s2_entry_perm_r", bitsJson value.«io_tlb_resp_bits_data_s2_entry_perm_r».toNat), ("io_tlb_resp_bits_data_s2_entry_perm_w", bitsJson value.«io_tlb_resp_bits_data_s2_entry_perm_w».toNat), ("io_tlb_resp_bits_data_s2_entry_perm_x", bitsJson value.«io_tlb_resp_bits_data_s2_entry_perm_x».toNat), ("io_tlb_resp_bits_data_s2_entry_ppn", bitsJson value.«io_tlb_resp_bits_data_s2_entry_ppn».toNat), ("io_tlb_resp_bits_data_s2_entry_tag", bitsJson value.«io_tlb_resp_bits_data_s2_entry_tag».toNat), ("io_tlb_resp_bits_data_s2_entry_vmid", bitsJson value.«io_tlb_resp_bits_data_s2_entry_vmid».toNat), ("io_tlb_resp_bits_data_s2_gaf", bitsJson value.«io_tlb_resp_bits_data_s2_gaf».toNat), ("io_tlb_resp_bits_data_s2_gpf", bitsJson value.«io_tlb_resp_bits_data_s2_gpf».toNat), ("io_tlb_resp_bits_data_s2xlate", bitsJson value.«io_tlb_resp_bits_data_s2xlate».toNat), ("io_tlb_resp_valid", bitsJson value.«io_tlb_resp_valid».toNat)]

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
