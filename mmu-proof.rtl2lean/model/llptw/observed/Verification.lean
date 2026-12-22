import «Slice»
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
  initial : BitVec 0 := 0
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

def inputWidth : Nat := 328
def freeInitialBits : Nat := 0
def initialFromWord (_word : Nat) : BitVec 0 := BitVec.ofNat _ (0)
def inputFromWord (word : Nat) : Model.Inputs := {
  «_bitmap_arb_io_out_valid» := BitVec.ofNat _ (word >>> 0)
  «entries_0_req_info_s2xlate» := BitVec.ofNat _ (word >>> 1)
  «entries_0_req_info_source» := BitVec.ofNat _ (word >>> 3)
  «entries_0_req_info_vpn» := BitVec.ofNat _ (word >>> 5)
  «entries_1_req_info_s2xlate» := BitVec.ofNat _ (word >>> 43)
  «entries_1_req_info_source» := BitVec.ofNat _ (word >>> 45)
  «entries_1_req_info_vpn» := BitVec.ofNat _ (word >>> 47)
  «entries_2_req_info_s2xlate» := BitVec.ofNat _ (word >>> 85)
  «entries_2_req_info_source» := BitVec.ofNat _ (word >>> 87)
  «entries_2_req_info_vpn» := BitVec.ofNat _ (word >>> 89)
  «entries_3_req_info_s2xlate» := BitVec.ofNat _ (word >>> 127)
  «entries_3_req_info_source» := BitVec.ofNat _ (word >>> 129)
  «entries_3_req_info_vpn» := BitVec.ofNat _ (word >>> 131)
  «entries_4_req_info_s2xlate» := BitVec.ofNat _ (word >>> 169)
  «entries_4_req_info_source» := BitVec.ofNat _ (word >>> 171)
  «entries_4_req_info_vpn» := BitVec.ofNat _ (word >>> 173)
  «entries_5_req_info_s2xlate» := BitVec.ofNat _ (word >>> 211)
  «entries_5_req_info_source» := BitVec.ofNat _ (word >>> 213)
  «entries_5_req_info_vpn» := BitVec.ofNat _ (word >>> 215)
  «io_csr_hgatp_changed» := BitVec.ofNat _ (word >>> 253)
  «io_csr_mbmc_BME» := BitVec.ofNat _ (word >>> 254)
  «io_csr_mbmc_CMODE» := BitVec.ofNat _ (word >>> 255)
  «io_csr_priv_virt_changed» := BitVec.ofNat _ (word >>> 256)
  «io_csr_satp_changed» := BitVec.ofNat _ (word >>> 257)
  «io_csr_vsatp_changed» := BitVec.ofNat _ (word >>> 258)
  «io_sfence_valid» := BitVec.ofNat _ (word >>> 259)
  «prev_id» := BitVec.ofNat _ (word >>> 260)
  «prev_vpn» := BitVec.ofNat _ (word >>> 264)
  «stalled_cache» := BitVec.ofNat _ (word >>> 302)
  «stalled_out» := BitVec.ofNat _ (word >>> 303)
  «state_0» := BitVec.ofNat _ (word >>> 304)
  «state_1» := BitVec.ofNat _ (word >>> 308)
  «state_2» := BitVec.ofNat _ (word >>> 312)
  «state_3» := BitVec.ofNat _ (word >>> 316)
  «state_4» := BitVec.ofNat _ (word >>> 320)
  «state_5» := BitVec.ofNat _ (word >>> 324)
}
def inputJson (value : Model.Inputs) : Json := Json.mkObj [("_bitmap_arb_io_out_valid", bitsJson value.«_bitmap_arb_io_out_valid».toNat), ("entries_0_req_info_s2xlate", bitsJson value.«entries_0_req_info_s2xlate».toNat), ("entries_0_req_info_source", bitsJson value.«entries_0_req_info_source».toNat), ("entries_0_req_info_vpn", bitsJson value.«entries_0_req_info_vpn».toNat), ("entries_1_req_info_s2xlate", bitsJson value.«entries_1_req_info_s2xlate».toNat), ("entries_1_req_info_source", bitsJson value.«entries_1_req_info_source».toNat), ("entries_1_req_info_vpn", bitsJson value.«entries_1_req_info_vpn».toNat), ("entries_2_req_info_s2xlate", bitsJson value.«entries_2_req_info_s2xlate».toNat), ("entries_2_req_info_source", bitsJson value.«entries_2_req_info_source».toNat), ("entries_2_req_info_vpn", bitsJson value.«entries_2_req_info_vpn».toNat), ("entries_3_req_info_s2xlate", bitsJson value.«entries_3_req_info_s2xlate».toNat), ("entries_3_req_info_source", bitsJson value.«entries_3_req_info_source».toNat), ("entries_3_req_info_vpn", bitsJson value.«entries_3_req_info_vpn».toNat), ("entries_4_req_info_s2xlate", bitsJson value.«entries_4_req_info_s2xlate».toNat), ("entries_4_req_info_source", bitsJson value.«entries_4_req_info_source».toNat), ("entries_4_req_info_vpn", bitsJson value.«entries_4_req_info_vpn».toNat), ("entries_5_req_info_s2xlate", bitsJson value.«entries_5_req_info_s2xlate».toNat), ("entries_5_req_info_source", bitsJson value.«entries_5_req_info_source».toNat), ("entries_5_req_info_vpn", bitsJson value.«entries_5_req_info_vpn».toNat), ("io_csr_hgatp_changed", bitsJson value.«io_csr_hgatp_changed».toNat), ("io_csr_mbmc_BME", bitsJson value.«io_csr_mbmc_BME».toNat), ("io_csr_mbmc_CMODE", bitsJson value.«io_csr_mbmc_CMODE».toNat), ("io_csr_priv_virt_changed", bitsJson value.«io_csr_priv_virt_changed».toNat), ("io_csr_satp_changed", bitsJson value.«io_csr_satp_changed».toNat), ("io_csr_vsatp_changed", bitsJson value.«io_csr_vsatp_changed».toNat), ("io_sfence_valid", bitsJson value.«io_sfence_valid».toNat), ("prev_id", bitsJson value.«prev_id».toNat), ("prev_vpn", bitsJson value.«prev_vpn».toNat), ("stalled_cache", bitsJson value.«stalled_cache».toNat), ("stalled_out", bitsJson value.«stalled_out».toNat), ("state_0", bitsJson value.«state_0».toNat), ("state_1", bitsJson value.«state_1».toNat), ("state_2", bitsJson value.«state_2».toNat), ("state_3", bitsJson value.«state_3».toNat), ("state_4", bitsJson value.«state_4».toNat), ("state_5", bitsJson value.«state_5».toNat)]
def outputJson (value : Model.Outputs) : Json := Json.mkObj [("observations", bitsJson value.«observations».toNat)]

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
