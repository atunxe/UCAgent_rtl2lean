import «Race»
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
  initial : BitVec 336 := 0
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

private def freeChunk_0 : Array Nat := #[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 160, 161, 162, 163, 164, 165, 166, 167, 168, 169, 170, 171, 172, 173, 174, 175, 176, 177, 178, 179, 180, 181, 182, 183, 184, 185, 186, 187, 188, 189, 190, 191, 192, 193, 194, 195, 196, 197, 198, 199, 200, 201, 202, 203, 204, 205, 206, 207, 208, 209, 210, 211, 212, 213, 214, 215, 216, 217, 218, 219, 220, 221, 222, 223, 224, 225, 226, 227, 228, 229, 230, 231, 232, 233, 234, 235, 236, 237, 238, 239, 240, 241, 242, 243, 244, 245, 246, 247, 248, 249, 250, 251, 252, 253, 254, 255]

private def freeChunk_1 : Array Nat := #[256, 257, 258, 259, 260, 261, 262, 263, 264, 265, 266, 267, 268, 269, 270, 271, 272, 273, 274, 275, 276, 277, 278, 279, 280, 281, 282, 283, 284, 285, 286, 287, 288, 289, 290, 291, 292, 293, 294, 295, 296, 297, 298, 299, 300, 301, 302, 303, 304, 305, 306, 307, 308, 309, 334, 335]

def inputWidth : Nat := 318
def freeInitialBits : Nat := 312
def initialFromWord (word : Nat) : BitVec 336 := BitVec.ofNat _ (initialWordAt freeChunk_0 (word >>> 0) |||
    initialWordAt freeChunk_1 (word >>> 256))
def inputFromWord (word : Nat) : Model.Inputs := {
  «io_csr_hgatp_changed» := BitVec.ofNat _ (word >>> 0)
  «io_csr_priv_virt_changed» := BitVec.ofNat _ (word >>> 1)
  «io_csr_satp_changed» := BitVec.ofNat _ (word >>> 2)
  «io_csr_vsatp_changed» := BitVec.ofNat _ (word >>> 3)
  «io_ptw_req_0_ready» := BitVec.ofNat _ (word >>> 4)
  «io_ptw_resp_bits_s1_addr_low» := BitVec.ofNat _ (word >>> 5)
  «io_ptw_resp_bits_s1_af» := BitVec.ofNat _ (word >>> 8)
  «io_ptw_resp_bits_s1_entry_asid» := BitVec.ofNat _ (word >>> 9)
  «io_ptw_resp_bits_s1_entry_level» := BitVec.ofNat _ (word >>> 25)
  «io_ptw_resp_bits_s1_entry_n» := BitVec.ofNat _ (word >>> 27)
  «io_ptw_resp_bits_s1_entry_pbmt» := BitVec.ofNat _ (word >>> 28)
  «io_ptw_resp_bits_s1_entry_perm_a» := BitVec.ofNat _ (word >>> 30)
  «io_ptw_resp_bits_s1_entry_perm_d» := BitVec.ofNat _ (word >>> 31)
  «io_ptw_resp_bits_s1_entry_perm_g» := BitVec.ofNat _ (word >>> 32)
  «io_ptw_resp_bits_s1_entry_perm_r» := BitVec.ofNat _ (word >>> 33)
  «io_ptw_resp_bits_s1_entry_perm_u» := BitVec.ofNat _ (word >>> 34)
  «io_ptw_resp_bits_s1_entry_perm_w» := BitVec.ofNat _ (word >>> 35)
  «io_ptw_resp_bits_s1_entry_perm_x» := BitVec.ofNat _ (word >>> 36)
  «io_ptw_resp_bits_s1_entry_ppn» := BitVec.ofNat _ (word >>> 37)
  «io_ptw_resp_bits_s1_entry_tag» := BitVec.ofNat _ (word >>> 78)
  «io_ptw_resp_bits_s1_entry_v» := BitVec.ofNat _ (word >>> 113)
  «io_ptw_resp_bits_s1_entry_vmid» := BitVec.ofNat _ (word >>> 114)
  «io_ptw_resp_bits_s1_pf» := BitVec.ofNat _ (word >>> 128)
  «io_ptw_resp_bits_s1_ppn_low_0» := BitVec.ofNat _ (word >>> 129)
  «io_ptw_resp_bits_s1_ppn_low_1» := BitVec.ofNat _ (word >>> 132)
  «io_ptw_resp_bits_s1_ppn_low_2» := BitVec.ofNat _ (word >>> 135)
  «io_ptw_resp_bits_s1_ppn_low_3» := BitVec.ofNat _ (word >>> 138)
  «io_ptw_resp_bits_s1_ppn_low_4» := BitVec.ofNat _ (word >>> 141)
  «io_ptw_resp_bits_s1_ppn_low_5» := BitVec.ofNat _ (word >>> 144)
  «io_ptw_resp_bits_s1_ppn_low_6» := BitVec.ofNat _ (word >>> 147)
  «io_ptw_resp_bits_s1_ppn_low_7» := BitVec.ofNat _ (word >>> 150)
  «io_ptw_resp_bits_s1_pteidx_0» := BitVec.ofNat _ (word >>> 153)
  «io_ptw_resp_bits_s1_pteidx_1» := BitVec.ofNat _ (word >>> 154)
  «io_ptw_resp_bits_s1_pteidx_2» := BitVec.ofNat _ (word >>> 155)
  «io_ptw_resp_bits_s1_pteidx_3» := BitVec.ofNat _ (word >>> 156)
  «io_ptw_resp_bits_s1_pteidx_4» := BitVec.ofNat _ (word >>> 157)
  «io_ptw_resp_bits_s1_pteidx_5» := BitVec.ofNat _ (word >>> 158)
  «io_ptw_resp_bits_s1_pteidx_6» := BitVec.ofNat _ (word >>> 159)
  «io_ptw_resp_bits_s1_pteidx_7» := BitVec.ofNat _ (word >>> 160)
  «io_ptw_resp_bits_s1_valididx_0» := BitVec.ofNat _ (word >>> 161)
  «io_ptw_resp_bits_s1_valididx_1» := BitVec.ofNat _ (word >>> 162)
  «io_ptw_resp_bits_s1_valididx_2» := BitVec.ofNat _ (word >>> 163)
  «io_ptw_resp_bits_s1_valididx_3» := BitVec.ofNat _ (word >>> 164)
  «io_ptw_resp_bits_s1_valididx_4» := BitVec.ofNat _ (word >>> 165)
  «io_ptw_resp_bits_s1_valididx_5» := BitVec.ofNat _ (word >>> 166)
  «io_ptw_resp_bits_s1_valididx_6» := BitVec.ofNat _ (word >>> 167)
  «io_ptw_resp_bits_s1_valididx_7» := BitVec.ofNat _ (word >>> 168)
  «io_ptw_resp_bits_s2_entry_level» := BitVec.ofNat _ (word >>> 169)
  «io_ptw_resp_bits_s2_entry_n» := BitVec.ofNat _ (word >>> 171)
  «io_ptw_resp_bits_s2_entry_pbmt» := BitVec.ofNat _ (word >>> 172)
  «io_ptw_resp_bits_s2_entry_perm_a» := BitVec.ofNat _ (word >>> 174)
  «io_ptw_resp_bits_s2_entry_perm_d» := BitVec.ofNat _ (word >>> 175)
  «io_ptw_resp_bits_s2_entry_perm_r» := BitVec.ofNat _ (word >>> 176)
  «io_ptw_resp_bits_s2_entry_perm_w» := BitVec.ofNat _ (word >>> 177)
  «io_ptw_resp_bits_s2_entry_perm_x» := BitVec.ofNat _ (word >>> 178)
  «io_ptw_resp_bits_s2_entry_ppn» := BitVec.ofNat _ (word >>> 179)
  «io_ptw_resp_bits_s2_entry_tag» := BitVec.ofNat _ (word >>> 217)
  «io_ptw_resp_bits_s2_entry_vmid» := BitVec.ofNat _ (word >>> 255)
  «io_ptw_resp_bits_s2_gaf» := BitVec.ofNat _ (word >>> 269)
  «io_ptw_resp_bits_s2_gpf» := BitVec.ofNat _ (word >>> 270)
  «io_ptw_resp_bits_s2xlate» := BitVec.ofNat _ (word >>> 271)
  «io_ptw_resp_valid» := BitVec.ofNat _ (word >>> 273)
  «io_sfence_valid» := BitVec.ofNat _ (word >>> 274)
  «io_tlb_req_0_bits_s2xlate» := BitVec.ofNat _ (word >>> 275)
  «io_tlb_req_0_bits_vpn» := BitVec.ofNat _ (word >>> 277)
  «io_tlb_req_0_valid» := BitVec.ofNat _ (word >>> 315)
  «io_tlb_resp_ready» := BitVec.ofNat _ (word >>> 316)
  «reset» := BitVec.ofNat _ (word >>> 317)
}
def inputJson (value : Model.Inputs) : Json := Json.mkObj [("io_csr_hgatp_changed", bitsJson value.«io_csr_hgatp_changed».toNat), ("io_csr_priv_virt_changed", bitsJson value.«io_csr_priv_virt_changed».toNat), ("io_csr_satp_changed", bitsJson value.«io_csr_satp_changed».toNat), ("io_csr_vsatp_changed", bitsJson value.«io_csr_vsatp_changed».toNat), ("io_ptw_req_0_ready", bitsJson value.«io_ptw_req_0_ready».toNat), ("io_ptw_resp_bits_s1_addr_low", bitsJson value.«io_ptw_resp_bits_s1_addr_low».toNat), ("io_ptw_resp_bits_s1_af", bitsJson value.«io_ptw_resp_bits_s1_af».toNat), ("io_ptw_resp_bits_s1_entry_asid", bitsJson value.«io_ptw_resp_bits_s1_entry_asid».toNat), ("io_ptw_resp_bits_s1_entry_level", bitsJson value.«io_ptw_resp_bits_s1_entry_level».toNat), ("io_ptw_resp_bits_s1_entry_n", bitsJson value.«io_ptw_resp_bits_s1_entry_n».toNat), ("io_ptw_resp_bits_s1_entry_pbmt", bitsJson value.«io_ptw_resp_bits_s1_entry_pbmt».toNat), ("io_ptw_resp_bits_s1_entry_perm_a", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_a».toNat), ("io_ptw_resp_bits_s1_entry_perm_d", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_d».toNat), ("io_ptw_resp_bits_s1_entry_perm_g", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_g».toNat), ("io_ptw_resp_bits_s1_entry_perm_r", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_r».toNat), ("io_ptw_resp_bits_s1_entry_perm_u", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_u».toNat), ("io_ptw_resp_bits_s1_entry_perm_w", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_w».toNat), ("io_ptw_resp_bits_s1_entry_perm_x", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_x».toNat), ("io_ptw_resp_bits_s1_entry_ppn", bitsJson value.«io_ptw_resp_bits_s1_entry_ppn».toNat), ("io_ptw_resp_bits_s1_entry_tag", bitsJson value.«io_ptw_resp_bits_s1_entry_tag».toNat), ("io_ptw_resp_bits_s1_entry_v", bitsJson value.«io_ptw_resp_bits_s1_entry_v».toNat), ("io_ptw_resp_bits_s1_entry_vmid", bitsJson value.«io_ptw_resp_bits_s1_entry_vmid».toNat), ("io_ptw_resp_bits_s1_pf", bitsJson value.«io_ptw_resp_bits_s1_pf».toNat), ("io_ptw_resp_bits_s1_ppn_low_0", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_0».toNat), ("io_ptw_resp_bits_s1_ppn_low_1", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_1».toNat), ("io_ptw_resp_bits_s1_ppn_low_2", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_2».toNat), ("io_ptw_resp_bits_s1_ppn_low_3", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_3».toNat), ("io_ptw_resp_bits_s1_ppn_low_4", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_4».toNat), ("io_ptw_resp_bits_s1_ppn_low_5", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_5».toNat), ("io_ptw_resp_bits_s1_ppn_low_6", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_6».toNat), ("io_ptw_resp_bits_s1_ppn_low_7", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_7».toNat), ("io_ptw_resp_bits_s1_pteidx_0", bitsJson value.«io_ptw_resp_bits_s1_pteidx_0».toNat), ("io_ptw_resp_bits_s1_pteidx_1", bitsJson value.«io_ptw_resp_bits_s1_pteidx_1».toNat), ("io_ptw_resp_bits_s1_pteidx_2", bitsJson value.«io_ptw_resp_bits_s1_pteidx_2».toNat), ("io_ptw_resp_bits_s1_pteidx_3", bitsJson value.«io_ptw_resp_bits_s1_pteidx_3».toNat), ("io_ptw_resp_bits_s1_pteidx_4", bitsJson value.«io_ptw_resp_bits_s1_pteidx_4».toNat), ("io_ptw_resp_bits_s1_pteidx_5", bitsJson value.«io_ptw_resp_bits_s1_pteidx_5».toNat), ("io_ptw_resp_bits_s1_pteidx_6", bitsJson value.«io_ptw_resp_bits_s1_pteidx_6».toNat), ("io_ptw_resp_bits_s1_pteidx_7", bitsJson value.«io_ptw_resp_bits_s1_pteidx_7».toNat), ("io_ptw_resp_bits_s1_valididx_0", bitsJson value.«io_ptw_resp_bits_s1_valididx_0».toNat), ("io_ptw_resp_bits_s1_valididx_1", bitsJson value.«io_ptw_resp_bits_s1_valididx_1».toNat), ("io_ptw_resp_bits_s1_valididx_2", bitsJson value.«io_ptw_resp_bits_s1_valididx_2».toNat), ("io_ptw_resp_bits_s1_valididx_3", bitsJson value.«io_ptw_resp_bits_s1_valididx_3».toNat), ("io_ptw_resp_bits_s1_valididx_4", bitsJson value.«io_ptw_resp_bits_s1_valididx_4».toNat), ("io_ptw_resp_bits_s1_valididx_5", bitsJson value.«io_ptw_resp_bits_s1_valididx_5».toNat), ("io_ptw_resp_bits_s1_valididx_6", bitsJson value.«io_ptw_resp_bits_s1_valididx_6».toNat), ("io_ptw_resp_bits_s1_valididx_7", bitsJson value.«io_ptw_resp_bits_s1_valididx_7».toNat), ("io_ptw_resp_bits_s2_entry_level", bitsJson value.«io_ptw_resp_bits_s2_entry_level».toNat), ("io_ptw_resp_bits_s2_entry_n", bitsJson value.«io_ptw_resp_bits_s2_entry_n».toNat), ("io_ptw_resp_bits_s2_entry_pbmt", bitsJson value.«io_ptw_resp_bits_s2_entry_pbmt».toNat), ("io_ptw_resp_bits_s2_entry_perm_a", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_a».toNat), ("io_ptw_resp_bits_s2_entry_perm_d", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_d».toNat), ("io_ptw_resp_bits_s2_entry_perm_r", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_r».toNat), ("io_ptw_resp_bits_s2_entry_perm_w", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_w».toNat), ("io_ptw_resp_bits_s2_entry_perm_x", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_x».toNat), ("io_ptw_resp_bits_s2_entry_ppn", bitsJson value.«io_ptw_resp_bits_s2_entry_ppn».toNat), ("io_ptw_resp_bits_s2_entry_tag", bitsJson value.«io_ptw_resp_bits_s2_entry_tag».toNat), ("io_ptw_resp_bits_s2_entry_vmid", bitsJson value.«io_ptw_resp_bits_s2_entry_vmid».toNat), ("io_ptw_resp_bits_s2_gaf", bitsJson value.«io_ptw_resp_bits_s2_gaf».toNat), ("io_ptw_resp_bits_s2_gpf", bitsJson value.«io_ptw_resp_bits_s2_gpf».toNat), ("io_ptw_resp_bits_s2xlate", bitsJson value.«io_ptw_resp_bits_s2xlate».toNat), ("io_ptw_resp_valid", bitsJson value.«io_ptw_resp_valid».toNat), ("io_sfence_valid", bitsJson value.«io_sfence_valid».toNat), ("io_tlb_req_0_bits_s2xlate", bitsJson value.«io_tlb_req_0_bits_s2xlate».toNat), ("io_tlb_req_0_bits_vpn", bitsJson value.«io_tlb_req_0_bits_vpn».toNat), ("io_tlb_req_0_valid", bitsJson value.«io_tlb_req_0_valid».toNat), ("io_tlb_resp_ready", bitsJson value.«io_tlb_resp_ready».toNat), ("reset", bitsJson value.«reset».toNat)]
def outputJson (value : Model.Outputs) : Json := Json.mkObj [("io_ptw_req_0_bits_s2xlate", bitsJson value.«io_ptw_req_0_bits_s2xlate».toNat), ("io_ptw_req_0_bits_vpn", bitsJson value.«io_ptw_req_0_bits_vpn».toNat), ("io_ptw_req_0_valid", bitsJson value.«io_ptw_req_0_valid».toNat), ("io_ptw_resp_ready", bitsJson value.«io_ptw_resp_ready».toNat), ("io_tlb_req_0_ready", bitsJson value.«io_tlb_req_0_ready».toNat), ("io_tlb_resp_bits_s1_addr_low", bitsJson value.«io_tlb_resp_bits_s1_addr_low».toNat), ("io_tlb_resp_bits_s1_af", bitsJson value.«io_tlb_resp_bits_s1_af».toNat), ("io_tlb_resp_bits_s1_entry_asid", bitsJson value.«io_tlb_resp_bits_s1_entry_asid».toNat), ("io_tlb_resp_bits_s1_entry_level", bitsJson value.«io_tlb_resp_bits_s1_entry_level».toNat), ("io_tlb_resp_bits_s1_entry_n", bitsJson value.«io_tlb_resp_bits_s1_entry_n».toNat), ("io_tlb_resp_bits_s1_entry_pbmt", bitsJson value.«io_tlb_resp_bits_s1_entry_pbmt».toNat), ("io_tlb_resp_bits_s1_entry_perm_a", bitsJson value.«io_tlb_resp_bits_s1_entry_perm_a».toNat), ("io_tlb_resp_bits_s1_entry_perm_d", bitsJson value.«io_tlb_resp_bits_s1_entry_perm_d».toNat), ("io_tlb_resp_bits_s1_entry_perm_g", bitsJson value.«io_tlb_resp_bits_s1_entry_perm_g».toNat), ("io_tlb_resp_bits_s1_entry_perm_r", bitsJson value.«io_tlb_resp_bits_s1_entry_perm_r».toNat), ("io_tlb_resp_bits_s1_entry_perm_u", bitsJson value.«io_tlb_resp_bits_s1_entry_perm_u».toNat), ("io_tlb_resp_bits_s1_entry_perm_w", bitsJson value.«io_tlb_resp_bits_s1_entry_perm_w».toNat), ("io_tlb_resp_bits_s1_entry_perm_x", bitsJson value.«io_tlb_resp_bits_s1_entry_perm_x».toNat), ("io_tlb_resp_bits_s1_entry_ppn", bitsJson value.«io_tlb_resp_bits_s1_entry_ppn».toNat), ("io_tlb_resp_bits_s1_entry_tag", bitsJson value.«io_tlb_resp_bits_s1_entry_tag».toNat), ("io_tlb_resp_bits_s1_entry_v", bitsJson value.«io_tlb_resp_bits_s1_entry_v».toNat), ("io_tlb_resp_bits_s1_entry_vmid", bitsJson value.«io_tlb_resp_bits_s1_entry_vmid».toNat), ("io_tlb_resp_bits_s1_pf", bitsJson value.«io_tlb_resp_bits_s1_pf».toNat), ("io_tlb_resp_bits_s1_ppn_low_0", bitsJson value.«io_tlb_resp_bits_s1_ppn_low_0».toNat), ("io_tlb_resp_bits_s1_ppn_low_1", bitsJson value.«io_tlb_resp_bits_s1_ppn_low_1».toNat), ("io_tlb_resp_bits_s1_ppn_low_2", bitsJson value.«io_tlb_resp_bits_s1_ppn_low_2».toNat), ("io_tlb_resp_bits_s1_ppn_low_3", bitsJson value.«io_tlb_resp_bits_s1_ppn_low_3».toNat), ("io_tlb_resp_bits_s1_ppn_low_4", bitsJson value.«io_tlb_resp_bits_s1_ppn_low_4».toNat), ("io_tlb_resp_bits_s1_ppn_low_5", bitsJson value.«io_tlb_resp_bits_s1_ppn_low_5».toNat), ("io_tlb_resp_bits_s1_ppn_low_6", bitsJson value.«io_tlb_resp_bits_s1_ppn_low_6».toNat), ("io_tlb_resp_bits_s1_ppn_low_7", bitsJson value.«io_tlb_resp_bits_s1_ppn_low_7».toNat), ("io_tlb_resp_bits_s1_pteidx_0", bitsJson value.«io_tlb_resp_bits_s1_pteidx_0».toNat), ("io_tlb_resp_bits_s1_pteidx_1", bitsJson value.«io_tlb_resp_bits_s1_pteidx_1».toNat), ("io_tlb_resp_bits_s1_pteidx_2", bitsJson value.«io_tlb_resp_bits_s1_pteidx_2».toNat), ("io_tlb_resp_bits_s1_pteidx_3", bitsJson value.«io_tlb_resp_bits_s1_pteidx_3».toNat), ("io_tlb_resp_bits_s1_pteidx_4", bitsJson value.«io_tlb_resp_bits_s1_pteidx_4».toNat), ("io_tlb_resp_bits_s1_pteidx_5", bitsJson value.«io_tlb_resp_bits_s1_pteidx_5».toNat), ("io_tlb_resp_bits_s1_pteidx_6", bitsJson value.«io_tlb_resp_bits_s1_pteidx_6».toNat), ("io_tlb_resp_bits_s1_pteidx_7", bitsJson value.«io_tlb_resp_bits_s1_pteidx_7».toNat), ("io_tlb_resp_bits_s1_valididx_0", bitsJson value.«io_tlb_resp_bits_s1_valididx_0».toNat), ("io_tlb_resp_bits_s1_valididx_1", bitsJson value.«io_tlb_resp_bits_s1_valididx_1».toNat), ("io_tlb_resp_bits_s1_valididx_2", bitsJson value.«io_tlb_resp_bits_s1_valididx_2».toNat), ("io_tlb_resp_bits_s1_valididx_3", bitsJson value.«io_tlb_resp_bits_s1_valididx_3».toNat), ("io_tlb_resp_bits_s1_valididx_4", bitsJson value.«io_tlb_resp_bits_s1_valididx_4».toNat), ("io_tlb_resp_bits_s1_valididx_5", bitsJson value.«io_tlb_resp_bits_s1_valididx_5».toNat), ("io_tlb_resp_bits_s1_valididx_6", bitsJson value.«io_tlb_resp_bits_s1_valididx_6».toNat), ("io_tlb_resp_bits_s1_valididx_7", bitsJson value.«io_tlb_resp_bits_s1_valididx_7».toNat), ("io_tlb_resp_bits_s2_entry_level", bitsJson value.«io_tlb_resp_bits_s2_entry_level».toNat), ("io_tlb_resp_bits_s2_entry_n", bitsJson value.«io_tlb_resp_bits_s2_entry_n».toNat), ("io_tlb_resp_bits_s2_entry_pbmt", bitsJson value.«io_tlb_resp_bits_s2_entry_pbmt».toNat), ("io_tlb_resp_bits_s2_entry_perm_a", bitsJson value.«io_tlb_resp_bits_s2_entry_perm_a».toNat), ("io_tlb_resp_bits_s2_entry_perm_d", bitsJson value.«io_tlb_resp_bits_s2_entry_perm_d».toNat), ("io_tlb_resp_bits_s2_entry_perm_r", bitsJson value.«io_tlb_resp_bits_s2_entry_perm_r».toNat), ("io_tlb_resp_bits_s2_entry_perm_w", bitsJson value.«io_tlb_resp_bits_s2_entry_perm_w».toNat), ("io_tlb_resp_bits_s2_entry_perm_x", bitsJson value.«io_tlb_resp_bits_s2_entry_perm_x».toNat), ("io_tlb_resp_bits_s2_entry_ppn", bitsJson value.«io_tlb_resp_bits_s2_entry_ppn».toNat), ("io_tlb_resp_bits_s2_entry_tag", bitsJson value.«io_tlb_resp_bits_s2_entry_tag».toNat), ("io_tlb_resp_bits_s2_entry_vmid", bitsJson value.«io_tlb_resp_bits_s2_entry_vmid».toNat), ("io_tlb_resp_bits_s2_gaf", bitsJson value.«io_tlb_resp_bits_s2_gaf».toNat), ("io_tlb_resp_bits_s2_gpf", bitsJson value.«io_tlb_resp_bits_s2_gpf».toNat), ("io_tlb_resp_bits_s2xlate", bitsJson value.«io_tlb_resp_bits_s2xlate».toNat), ("io_tlb_resp_valid", bitsJson value.«io_tlb_resp_valid».toNat)]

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
