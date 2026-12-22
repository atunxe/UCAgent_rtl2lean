import «Bitmap»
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
  initial : BitVec 1447 := 0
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

def inputWidth : Nat := 701
def freeInitialBits : Nat := 1447
def initialFromWord (word : Nat) : BitVec 1447 := BitVec.ofNat _ (word)
def inputFromWord (word : Nat) : Model.Inputs := {
  «io_cache_req_ready» := BitVec.ofNat _ (word >>> 0)
  «io_cache_resp_bits_cfs_0» := BitVec.ofNat _ (word >>> 1)
  «io_cache_resp_bits_cfs_1» := BitVec.ofNat _ (word >>> 2)
  «io_cache_resp_bits_cfs_2» := BitVec.ofNat _ (word >>> 3)
  «io_cache_resp_bits_cfs_3» := BitVec.ofNat _ (word >>> 4)
  «io_cache_resp_bits_cfs_4» := BitVec.ofNat _ (word >>> 5)
  «io_cache_resp_bits_cfs_5» := BitVec.ofNat _ (word >>> 6)
  «io_cache_resp_bits_cfs_6» := BitVec.ofNat _ (word >>> 7)
  «io_cache_resp_bits_cfs_7» := BitVec.ofNat _ (word >>> 8)
  «io_cache_resp_bits_hit» := BitVec.ofNat _ (word >>> 9)
  «io_cache_resp_bits_order» := BitVec.ofNat _ (word >>> 10)
  «io_cache_resp_valid» := BitVec.ofNat _ (word >>> 18)
  «io_csr_hgatp_changed» := BitVec.ofNat _ (word >>> 19)
  «io_csr_mbmc_BMA» := BitVec.ofNat _ (word >>> 20)
  «io_csr_priv_virt_changed» := BitVec.ofNat _ (word >>> 78)
  «io_csr_satp_changed» := BitVec.ofNat _ (word >>> 79)
  «io_csr_vsatp_changed» := BitVec.ofNat _ (word >>> 80)
  «io_mem_req_mask_0» := BitVec.ofNat _ (word >>> 81)
  «io_mem_req_mask_1» := BitVec.ofNat _ (word >>> 82)
  «io_mem_req_mask_2» := BitVec.ofNat _ (word >>> 83)
  «io_mem_req_mask_3» := BitVec.ofNat _ (word >>> 84)
  «io_mem_req_mask_4» := BitVec.ofNat _ (word >>> 85)
  «io_mem_req_mask_5» := BitVec.ofNat _ (word >>> 86)
  «io_mem_req_mask_6» := BitVec.ofNat _ (word >>> 87)
  «io_mem_req_mask_7» := BitVec.ofNat _ (word >>> 88)
  «io_mem_req_ready» := BitVec.ofNat _ (word >>> 89)
  «io_mem_resp_bits_id» := BitVec.ofNat _ (word >>> 90)
  «io_mem_resp_bits_value» := BitVec.ofNat _ (word >>> 94)
  «io_mem_resp_valid» := BitVec.ofNat _ (word >>> 606)
  «io_pmp_resp_ld» := BitVec.ofNat _ (word >>> 607)
  «io_pmp_resp_mmio» := BitVec.ofNat _ (word >>> 608)
  «io_req_bits_bmppn» := BitVec.ofNat _ (word >>> 609)
  «io_req_bits_hptw_bypassed» := BitVec.ofNat _ (word >>> 645)
  «io_req_bits_id» := BitVec.ofNat _ (word >>> 646)
  «io_req_bits_level» := BitVec.ofNat _ (word >>> 649)
  «io_req_bits_n» := BitVec.ofNat _ (word >>> 651)
  «io_req_bits_s2xlate» := BitVec.ofNat _ (word >>> 652)
  «io_req_bits_vpn» := BitVec.ofNat _ (word >>> 654)
  «io_req_bits_way_info» := BitVec.ofNat _ (word >>> 692)
  «io_req_valid» := BitVec.ofNat _ (word >>> 696)
  «io_resp_ready» := BitVec.ofNat _ (word >>> 697)
  «io_sfence_valid» := BitVec.ofNat _ (word >>> 698)
  «io_wakeup_ready» := BitVec.ofNat _ (word >>> 699)
  «reset» := BitVec.ofNat _ (word >>> 700)
}
def inputJson (value : Model.Inputs) : Json := Json.mkObj [("io_cache_req_ready", bitsJson value.«io_cache_req_ready».toNat), ("io_cache_resp_bits_cfs_0", bitsJson value.«io_cache_resp_bits_cfs_0».toNat), ("io_cache_resp_bits_cfs_1", bitsJson value.«io_cache_resp_bits_cfs_1».toNat), ("io_cache_resp_bits_cfs_2", bitsJson value.«io_cache_resp_bits_cfs_2».toNat), ("io_cache_resp_bits_cfs_3", bitsJson value.«io_cache_resp_bits_cfs_3».toNat), ("io_cache_resp_bits_cfs_4", bitsJson value.«io_cache_resp_bits_cfs_4».toNat), ("io_cache_resp_bits_cfs_5", bitsJson value.«io_cache_resp_bits_cfs_5».toNat), ("io_cache_resp_bits_cfs_6", bitsJson value.«io_cache_resp_bits_cfs_6».toNat), ("io_cache_resp_bits_cfs_7", bitsJson value.«io_cache_resp_bits_cfs_7».toNat), ("io_cache_resp_bits_hit", bitsJson value.«io_cache_resp_bits_hit».toNat), ("io_cache_resp_bits_order", bitsJson value.«io_cache_resp_bits_order».toNat), ("io_cache_resp_valid", bitsJson value.«io_cache_resp_valid».toNat), ("io_csr_hgatp_changed", bitsJson value.«io_csr_hgatp_changed».toNat), ("io_csr_mbmc_BMA", bitsJson value.«io_csr_mbmc_BMA».toNat), ("io_csr_priv_virt_changed", bitsJson value.«io_csr_priv_virt_changed».toNat), ("io_csr_satp_changed", bitsJson value.«io_csr_satp_changed».toNat), ("io_csr_vsatp_changed", bitsJson value.«io_csr_vsatp_changed».toNat), ("io_mem_req_mask_0", bitsJson value.«io_mem_req_mask_0».toNat), ("io_mem_req_mask_1", bitsJson value.«io_mem_req_mask_1».toNat), ("io_mem_req_mask_2", bitsJson value.«io_mem_req_mask_2».toNat), ("io_mem_req_mask_3", bitsJson value.«io_mem_req_mask_3».toNat), ("io_mem_req_mask_4", bitsJson value.«io_mem_req_mask_4».toNat), ("io_mem_req_mask_5", bitsJson value.«io_mem_req_mask_5».toNat), ("io_mem_req_mask_6", bitsJson value.«io_mem_req_mask_6».toNat), ("io_mem_req_mask_7", bitsJson value.«io_mem_req_mask_7».toNat), ("io_mem_req_ready", bitsJson value.«io_mem_req_ready».toNat), ("io_mem_resp_bits_id", bitsJson value.«io_mem_resp_bits_id».toNat), ("io_mem_resp_bits_value", bitsJson value.«io_mem_resp_bits_value».toNat), ("io_mem_resp_valid", bitsJson value.«io_mem_resp_valid».toNat), ("io_pmp_resp_ld", bitsJson value.«io_pmp_resp_ld».toNat), ("io_pmp_resp_mmio", bitsJson value.«io_pmp_resp_mmio».toNat), ("io_req_bits_bmppn", bitsJson value.«io_req_bits_bmppn».toNat), ("io_req_bits_hptw_bypassed", bitsJson value.«io_req_bits_hptw_bypassed».toNat), ("io_req_bits_id", bitsJson value.«io_req_bits_id».toNat), ("io_req_bits_level", bitsJson value.«io_req_bits_level».toNat), ("io_req_bits_n", bitsJson value.«io_req_bits_n».toNat), ("io_req_bits_s2xlate", bitsJson value.«io_req_bits_s2xlate».toNat), ("io_req_bits_vpn", bitsJson value.«io_req_bits_vpn».toNat), ("io_req_bits_way_info", bitsJson value.«io_req_bits_way_info».toNat), ("io_req_valid", bitsJson value.«io_req_valid».toNat), ("io_resp_ready", bitsJson value.«io_resp_ready».toNat), ("io_sfence_valid", bitsJson value.«io_sfence_valid».toNat), ("io_wakeup_ready", bitsJson value.«io_wakeup_ready».toNat), ("reset", bitsJson value.«reset».toNat)]
def outputJson (value : Model.Outputs) : Json := Json.mkObj [("io_cache_req_bits_order", bitsJson value.«io_cache_req_bits_order».toNat), ("io_cache_req_bits_tag", bitsJson value.«io_cache_req_bits_tag».toNat), ("io_cache_req_valid", bitsJson value.«io_cache_req_valid».toNat), ("io_cache_resp_ready", bitsJson value.«io_cache_resp_ready».toNat), ("io_mem_req_bits_addr", bitsJson value.«io_mem_req_bits_addr».toNat), ("io_mem_req_bits_id", bitsJson value.«io_mem_req_bits_id».toNat), ("io_mem_req_valid", bitsJson value.«io_mem_req_valid».toNat), ("io_pmp_req_bits_addr", bitsJson value.«io_pmp_req_bits_addr».toNat), ("io_refill_bits_data", bitsJson value.«io_refill_bits_data».toNat), ("io_refill_bits_tag", bitsJson value.«io_refill_bits_tag».toNat), ("io_refill_valid", bitsJson value.«io_refill_valid».toNat), ("io_req_ready", bitsJson value.«io_req_ready».toNat), ("io_resp_bits_cf", bitsJson value.«io_resp_bits_cf».toNat), ("io_resp_bits_cfs_0", bitsJson value.«io_resp_bits_cfs_0».toNat), ("io_resp_bits_cfs_1", bitsJson value.«io_resp_bits_cfs_1».toNat), ("io_resp_bits_cfs_2", bitsJson value.«io_resp_bits_cfs_2».toNat), ("io_resp_bits_cfs_3", bitsJson value.«io_resp_bits_cfs_3».toNat), ("io_resp_bits_cfs_4", bitsJson value.«io_resp_bits_cfs_4».toNat), ("io_resp_bits_cfs_5", bitsJson value.«io_resp_bits_cfs_5».toNat), ("io_resp_bits_cfs_6", bitsJson value.«io_resp_bits_cfs_6».toNat), ("io_resp_bits_cfs_7", bitsJson value.«io_resp_bits_cfs_7».toNat), ("io_resp_bits_id", bitsJson value.«io_resp_bits_id».toNat), ("io_resp_valid", bitsJson value.«io_resp_valid».toNat), ("io_wakeup_bits_check_success", bitsJson value.«io_wakeup_bits_check_success».toNat), ("io_wakeup_bits_pte_index", bitsJson value.«io_wakeup_bits_pte_index».toNat), ("io_wakeup_bits_s2xlate", bitsJson value.«io_wakeup_bits_s2xlate».toNat), ("io_wakeup_bits_setIndex", bitsJson value.«io_wakeup_bits_setIndex».toNat), ("io_wakeup_bits_tag", bitsJson value.«io_wakeup_bits_tag».toNat), ("io_wakeup_bits_way_info", bitsJson value.«io_wakeup_bits_way_info».toNat), ("io_wakeup_valid", bitsJson value.«io_wakeup_valid».toNat)]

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
