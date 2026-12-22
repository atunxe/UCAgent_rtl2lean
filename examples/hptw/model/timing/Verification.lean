import «Observe»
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
  initial : BitVec 226 := 0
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

def inputWidth : Nat := 818
def freeInitialBits : Nat := 219
def initialFromWord (word : Nat) : BitVec 226 := BitVec.ofNat _ (initialWordAt #[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 160, 161, 162, 163, 164, 165, 166, 167, 168, 169, 170, 171, 172, 173, 174, 176, 177, 178, 179, 180, 181, 188, 189, 190, 191, 192, 193, 194, 195, 196, 197, 198, 199, 200, 201, 202, 203, 204, 205, 206, 207, 208, 209, 210, 211, 212, 213, 214, 215, 216, 217, 218, 219, 220, 221, 222, 223, 224, 225] (word >>> 0))
def inputFromWord (word : Nat) : Model.Inputs := {
  «io_bitmap_req_ready» := BitVec.ofNat _ (word >>> 0)
  «io_bitmap_resp_bits_cf» := BitVec.ofNat _ (word >>> 1)
  «io_bitmap_resp_valid» := BitVec.ofNat _ (word >>> 2)
  «io_csr_hgatp_changed» := BitVec.ofNat _ (word >>> 3)
  «io_csr_hgatp_mode» := BitVec.ofNat _ (word >>> 4)
  «io_csr_hgatp_ppn» := BitVec.ofNat _ (word >>> 8)
  «io_csr_hgatp_vmid» := BitVec.ofNat _ (word >>> 52)
  «io_csr_mPBMTE» := BitVec.ofNat _ (word >>> 68)
  «io_csr_mbmc_BME» := BitVec.ofNat _ (word >>> 69)
  «io_csr_mbmc_CMODE» := BitVec.ofNat _ (word >>> 70)
  «io_csr_priv_virt_changed» := BitVec.ofNat _ (word >>> 71)
  «io_csr_satp_changed» := BitVec.ofNat _ (word >>> 72)
  «io_csr_vsatp_changed» := BitVec.ofNat _ (word >>> 73)
  «io_l0_way_info» := BitVec.ofNat _ (word >>> 74)
  «io_mem_mask» := BitVec.ofNat _ (word >>> 78)
  «io_mem_req_ready» := BitVec.ofNat _ (word >>> 79)
  «io_mem_resp_bits» := BitVec.ofNat _ (word >>> 80)
  «io_mem_resp_valid» := BitVec.ofNat _ (word >>> 144)
  «io_pmp_resp_ld» := BitVec.ofNat _ (word >>> 145)
  «io_pmp_resp_mmio» := BitVec.ofNat _ (word >>> 146)
  «io_req_bits_bitmapCheck_SPlevel» := BitVec.ofNat _ (word >>> 147)
  «io_req_bits_bitmapCheck_fromSP» := BitVec.ofNat _ (word >>> 149)
  «io_req_bits_bitmapCheck_hitway» := BitVec.ofNat _ (word >>> 150)
  «io_req_bits_bitmapCheck_jmp_bitmap_check» := BitVec.ofNat _ (word >>> 154)
  «io_req_bits_bitmapCheck_pte» := BitVec.ofNat _ (word >>> 155)
  «io_req_bits_bitmapCheck_ptes_0» := BitVec.ofNat _ (word >>> 219)
  «io_req_bits_bitmapCheck_ptes_1» := BitVec.ofNat _ (word >>> 283)
  «io_req_bits_bitmapCheck_ptes_2» := BitVec.ofNat _ (word >>> 347)
  «io_req_bits_bitmapCheck_ptes_3» := BitVec.ofNat _ (word >>> 411)
  «io_req_bits_bitmapCheck_ptes_4» := BitVec.ofNat _ (word >>> 475)
  «io_req_bits_bitmapCheck_ptes_5» := BitVec.ofNat _ (word >>> 539)
  «io_req_bits_bitmapCheck_ptes_6» := BitVec.ofNat _ (word >>> 603)
  «io_req_bits_bitmapCheck_ptes_7» := BitVec.ofNat _ (word >>> 667)
  «io_req_bits_bypassed» := BitVec.ofNat _ (word >>> 731)
  «io_req_bits_gvpn» := BitVec.ofNat _ (word >>> 732)
  «io_req_bits_id» := BitVec.ofNat _ (word >>> 770)
  «io_req_bits_l1Hit» := BitVec.ofNat _ (word >>> 773)
  «io_req_bits_l2Hit» := BitVec.ofNat _ (word >>> 774)
  «io_req_bits_l3Hit» := BitVec.ofNat _ (word >>> 775)
  «io_req_bits_ppn» := BitVec.ofNat _ (word >>> 776)
  «io_req_bits_source» := BitVec.ofNat _ (word >>> 812)
  «io_req_valid» := BitVec.ofNat _ (word >>> 814)
  «io_resp_ready» := BitVec.ofNat _ (word >>> 815)
  «io_sfence_valid» := BitVec.ofNat _ (word >>> 816)
  «reset» := BitVec.ofNat _ (word >>> 817)
}
def inputJson (value : Model.Inputs) : Json := Json.mkObj [("io_bitmap_req_ready", bitsJson value.«io_bitmap_req_ready».toNat), ("io_bitmap_resp_bits_cf", bitsJson value.«io_bitmap_resp_bits_cf».toNat), ("io_bitmap_resp_valid", bitsJson value.«io_bitmap_resp_valid».toNat), ("io_csr_hgatp_changed", bitsJson value.«io_csr_hgatp_changed».toNat), ("io_csr_hgatp_mode", bitsJson value.«io_csr_hgatp_mode».toNat), ("io_csr_hgatp_ppn", bitsJson value.«io_csr_hgatp_ppn».toNat), ("io_csr_hgatp_vmid", bitsJson value.«io_csr_hgatp_vmid».toNat), ("io_csr_mPBMTE", bitsJson value.«io_csr_mPBMTE».toNat), ("io_csr_mbmc_BME", bitsJson value.«io_csr_mbmc_BME».toNat), ("io_csr_mbmc_CMODE", bitsJson value.«io_csr_mbmc_CMODE».toNat), ("io_csr_priv_virt_changed", bitsJson value.«io_csr_priv_virt_changed».toNat), ("io_csr_satp_changed", bitsJson value.«io_csr_satp_changed».toNat), ("io_csr_vsatp_changed", bitsJson value.«io_csr_vsatp_changed».toNat), ("io_l0_way_info", bitsJson value.«io_l0_way_info».toNat), ("io_mem_mask", bitsJson value.«io_mem_mask».toNat), ("io_mem_req_ready", bitsJson value.«io_mem_req_ready».toNat), ("io_mem_resp_bits", bitsJson value.«io_mem_resp_bits».toNat), ("io_mem_resp_valid", bitsJson value.«io_mem_resp_valid».toNat), ("io_pmp_resp_ld", bitsJson value.«io_pmp_resp_ld».toNat), ("io_pmp_resp_mmio", bitsJson value.«io_pmp_resp_mmio».toNat), ("io_req_bits_bitmapCheck_SPlevel", bitsJson value.«io_req_bits_bitmapCheck_SPlevel».toNat), ("io_req_bits_bitmapCheck_fromSP", bitsJson value.«io_req_bits_bitmapCheck_fromSP».toNat), ("io_req_bits_bitmapCheck_hitway", bitsJson value.«io_req_bits_bitmapCheck_hitway».toNat), ("io_req_bits_bitmapCheck_jmp_bitmap_check", bitsJson value.«io_req_bits_bitmapCheck_jmp_bitmap_check».toNat), ("io_req_bits_bitmapCheck_pte", bitsJson value.«io_req_bits_bitmapCheck_pte».toNat), ("io_req_bits_bitmapCheck_ptes_0", bitsJson value.«io_req_bits_bitmapCheck_ptes_0».toNat), ("io_req_bits_bitmapCheck_ptes_1", bitsJson value.«io_req_bits_bitmapCheck_ptes_1».toNat), ("io_req_bits_bitmapCheck_ptes_2", bitsJson value.«io_req_bits_bitmapCheck_ptes_2».toNat), ("io_req_bits_bitmapCheck_ptes_3", bitsJson value.«io_req_bits_bitmapCheck_ptes_3».toNat), ("io_req_bits_bitmapCheck_ptes_4", bitsJson value.«io_req_bits_bitmapCheck_ptes_4».toNat), ("io_req_bits_bitmapCheck_ptes_5", bitsJson value.«io_req_bits_bitmapCheck_ptes_5».toNat), ("io_req_bits_bitmapCheck_ptes_6", bitsJson value.«io_req_bits_bitmapCheck_ptes_6».toNat), ("io_req_bits_bitmapCheck_ptes_7", bitsJson value.«io_req_bits_bitmapCheck_ptes_7».toNat), ("io_req_bits_bypassed", bitsJson value.«io_req_bits_bypassed».toNat), ("io_req_bits_gvpn", bitsJson value.«io_req_bits_gvpn».toNat), ("io_req_bits_id", bitsJson value.«io_req_bits_id».toNat), ("io_req_bits_l1Hit", bitsJson value.«io_req_bits_l1Hit».toNat), ("io_req_bits_l2Hit", bitsJson value.«io_req_bits_l2Hit».toNat), ("io_req_bits_l3Hit", bitsJson value.«io_req_bits_l3Hit».toNat), ("io_req_bits_ppn", bitsJson value.«io_req_bits_ppn».toNat), ("io_req_bits_source", bitsJson value.«io_req_bits_source».toNat), ("io_req_valid", bitsJson value.«io_req_valid».toNat), ("io_resp_ready", bitsJson value.«io_resp_ready».toNat), ("io_sfence_valid", bitsJson value.«io_sfence_valid».toNat), ("reset", bitsJson value.«reset».toNat)]
def outputJson (value : Model.Outputs) : Json := Json.mkObj [("io_bitmap_req_bits_bmppn", bitsJson value.«io_bitmap_req_bits_bmppn».toNat), ("io_bitmap_req_bits_hptw_bypassed", bitsJson value.«io_bitmap_req_bits_hptw_bypassed».toNat), ("io_bitmap_req_bits_level", bitsJson value.«io_bitmap_req_bits_level».toNat), ("io_bitmap_req_bits_n", bitsJson value.«io_bitmap_req_bits_n».toNat), ("io_bitmap_req_bits_vpn", bitsJson value.«io_bitmap_req_bits_vpn».toNat), ("io_bitmap_req_bits_way_info", bitsJson value.«io_bitmap_req_bits_way_info».toNat), ("io_bitmap_req_valid", bitsJson value.«io_bitmap_req_valid».toNat), ("io_bitmap_resp_ready", bitsJson value.«io_bitmap_resp_ready».toNat), ("io_mem_req_bits_addr", bitsJson value.«io_mem_req_bits_addr».toNat), ("io_mem_req_bits_hptw_bypassed", bitsJson value.«io_mem_req_bits_hptw_bypassed».toNat), ("io_mem_req_valid", bitsJson value.«io_mem_req_valid».toNat), ("io_pmp_req_bits_addr", bitsJson value.«io_pmp_req_bits_addr».toNat), ("io_refill_level", bitsJson value.«io_refill_level».toNat), ("io_refill_req_info_source", bitsJson value.«io_refill_req_info_source».toNat), ("io_refill_req_info_vpn", bitsJson value.«io_refill_req_info_vpn».toNat), ("io_req_ready", bitsJson value.«io_req_ready».toNat), ("io_resp_bits_id", bitsJson value.«io_resp_bits_id».toNat), ("io_resp_bits_resp_entry_level", bitsJson value.«io_resp_bits_resp_entry_level».toNat), ("io_resp_bits_resp_entry_n", bitsJson value.«io_resp_bits_resp_entry_n».toNat), ("io_resp_bits_resp_entry_pbmt", bitsJson value.«io_resp_bits_resp_entry_pbmt».toNat), ("io_resp_bits_resp_entry_perm_a", bitsJson value.«io_resp_bits_resp_entry_perm_a».toNat), ("io_resp_bits_resp_entry_perm_d", bitsJson value.«io_resp_bits_resp_entry_perm_d».toNat), ("io_resp_bits_resp_entry_perm_r", bitsJson value.«io_resp_bits_resp_entry_perm_r».toNat), ("io_resp_bits_resp_entry_perm_w", bitsJson value.«io_resp_bits_resp_entry_perm_w».toNat), ("io_resp_bits_resp_entry_perm_x", bitsJson value.«io_resp_bits_resp_entry_perm_x».toNat), ("io_resp_bits_resp_entry_ppn", bitsJson value.«io_resp_bits_resp_entry_ppn».toNat), ("io_resp_bits_resp_entry_tag", bitsJson value.«io_resp_bits_resp_entry_tag».toNat), ("io_resp_bits_resp_entry_vmid", bitsJson value.«io_resp_bits_resp_entry_vmid».toNat), ("io_resp_bits_resp_gaf", bitsJson value.«io_resp_bits_resp_gaf».toNat), ("io_resp_bits_resp_gpf", bitsJson value.«io_resp_bits_resp_gpf».toNat), ("io_resp_valid", bitsJson value.«io_resp_valid».toNat)]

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
