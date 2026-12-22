import «Pipeline»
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
  initial : BitVec 230 := 0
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

def inputWidth : Nat := 131
def freeInitialBits : Nat := 230
def initialFromWord (word : Nat) : BitVec 230 := BitVec.ofNat _ (word)
def inputFromWord (word : Nat) : Model.Inputs := {
  «_ptw_io_perf_0_value» := BitVec.ofNat _ (word >>> 0)
  «_ptw_io_perf_10_value» := BitVec.ofNat _ (word >>> 6)
  «_ptw_io_perf_11_value» := BitVec.ofNat _ (word >>> 12)
  «_ptw_io_perf_12_value» := BitVec.ofNat _ (word >>> 18)
  «_ptw_io_perf_13_value» := BitVec.ofNat _ (word >>> 24)
  «_ptw_io_perf_14_value» := BitVec.ofNat _ (word >>> 30)
  «_ptw_io_perf_15_value» := BitVec.ofNat _ (word >>> 36)
  «_ptw_io_perf_16_value» := BitVec.ofNat _ (word >>> 42)
  «_ptw_io_perf_17_value» := BitVec.ofNat _ (word >>> 48)
  «_ptw_io_perf_18_value» := BitVec.ofNat _ (word >>> 54)
  «_ptw_io_perf_1_value» := BitVec.ofNat _ (word >>> 60)
  «_ptw_io_perf_2_value» := BitVec.ofNat _ (word >>> 66)
  «_ptw_io_perf_3_value» := BitVec.ofNat _ (word >>> 72)
  «_ptw_io_perf_4_value» := BitVec.ofNat _ (word >>> 78)
  «_ptw_io_perf_5_value» := BitVec.ofNat _ (word >>> 84)
  «_ptw_io_perf_6_value» := BitVec.ofNat _ (word >>> 90)
  «_ptw_io_perf_7_value» := BitVec.ofNat _ (word >>> 96)
  «_ptw_io_perf_8_value» := BitVec.ofNat _ (word >>> 102)
  «_ptw_io_perf_9_value» := BitVec.ofNat _ (word >>> 108)
  «io_wfi_wfiReq» := BitVec.ofNat _ (word >>> 114)
  «waiting_resp_0» := BitVec.ofNat _ (word >>> 115)
  «waiting_resp_1» := BitVec.ofNat _ (word >>> 116)
  «waiting_resp_10» := BitVec.ofNat _ (word >>> 117)
  «waiting_resp_11» := BitVec.ofNat _ (word >>> 118)
  «waiting_resp_12» := BitVec.ofNat _ (word >>> 119)
  «waiting_resp_13» := BitVec.ofNat _ (word >>> 120)
  «waiting_resp_14» := BitVec.ofNat _ (word >>> 121)
  «waiting_resp_15» := BitVec.ofNat _ (word >>> 122)
  «waiting_resp_2» := BitVec.ofNat _ (word >>> 123)
  «waiting_resp_3» := BitVec.ofNat _ (word >>> 124)
  «waiting_resp_4» := BitVec.ofNat _ (word >>> 125)
  «waiting_resp_5» := BitVec.ofNat _ (word >>> 126)
  «waiting_resp_6» := BitVec.ofNat _ (word >>> 127)
  «waiting_resp_7» := BitVec.ofNat _ (word >>> 128)
  «waiting_resp_8» := BitVec.ofNat _ (word >>> 129)
  «waiting_resp_9» := BitVec.ofNat _ (word >>> 130)
}
def inputJson (value : Model.Inputs) : Json := Json.mkObj [("_ptw_io_perf_0_value", bitsJson value.«_ptw_io_perf_0_value».toNat), ("_ptw_io_perf_10_value", bitsJson value.«_ptw_io_perf_10_value».toNat), ("_ptw_io_perf_11_value", bitsJson value.«_ptw_io_perf_11_value».toNat), ("_ptw_io_perf_12_value", bitsJson value.«_ptw_io_perf_12_value».toNat), ("_ptw_io_perf_13_value", bitsJson value.«_ptw_io_perf_13_value».toNat), ("_ptw_io_perf_14_value", bitsJson value.«_ptw_io_perf_14_value».toNat), ("_ptw_io_perf_15_value", bitsJson value.«_ptw_io_perf_15_value».toNat), ("_ptw_io_perf_16_value", bitsJson value.«_ptw_io_perf_16_value».toNat), ("_ptw_io_perf_17_value", bitsJson value.«_ptw_io_perf_17_value».toNat), ("_ptw_io_perf_18_value", bitsJson value.«_ptw_io_perf_18_value».toNat), ("_ptw_io_perf_1_value", bitsJson value.«_ptw_io_perf_1_value».toNat), ("_ptw_io_perf_2_value", bitsJson value.«_ptw_io_perf_2_value».toNat), ("_ptw_io_perf_3_value", bitsJson value.«_ptw_io_perf_3_value».toNat), ("_ptw_io_perf_4_value", bitsJson value.«_ptw_io_perf_4_value».toNat), ("_ptw_io_perf_5_value", bitsJson value.«_ptw_io_perf_5_value».toNat), ("_ptw_io_perf_6_value", bitsJson value.«_ptw_io_perf_6_value».toNat), ("_ptw_io_perf_7_value", bitsJson value.«_ptw_io_perf_7_value».toNat), ("_ptw_io_perf_8_value", bitsJson value.«_ptw_io_perf_8_value».toNat), ("_ptw_io_perf_9_value", bitsJson value.«_ptw_io_perf_9_value».toNat), ("io_wfi_wfiReq", bitsJson value.«io_wfi_wfiReq».toNat), ("waiting_resp_0", bitsJson value.«waiting_resp_0».toNat), ("waiting_resp_1", bitsJson value.«waiting_resp_1».toNat), ("waiting_resp_10", bitsJson value.«waiting_resp_10».toNat), ("waiting_resp_11", bitsJson value.«waiting_resp_11».toNat), ("waiting_resp_12", bitsJson value.«waiting_resp_12».toNat), ("waiting_resp_13", bitsJson value.«waiting_resp_13».toNat), ("waiting_resp_14", bitsJson value.«waiting_resp_14».toNat), ("waiting_resp_15", bitsJson value.«waiting_resp_15».toNat), ("waiting_resp_2", bitsJson value.«waiting_resp_2».toNat), ("waiting_resp_3", bitsJson value.«waiting_resp_3».toNat), ("waiting_resp_4", bitsJson value.«waiting_resp_4».toNat), ("waiting_resp_5", bitsJson value.«waiting_resp_5».toNat), ("waiting_resp_6", bitsJson value.«waiting_resp_6».toNat), ("waiting_resp_7", bitsJson value.«waiting_resp_7».toNat), ("waiting_resp_8", bitsJson value.«waiting_resp_8».toNat), ("waiting_resp_9", bitsJson value.«waiting_resp_9».toNat)]
def outputJson (value : Model.Outputs) : Json := Json.mkObj [("io_perf_0_value", bitsJson value.«io_perf_0_value».toNat), ("io_perf_10_value", bitsJson value.«io_perf_10_value».toNat), ("io_perf_11_value", bitsJson value.«io_perf_11_value».toNat), ("io_perf_12_value", bitsJson value.«io_perf_12_value».toNat), ("io_perf_13_value", bitsJson value.«io_perf_13_value».toNat), ("io_perf_14_value", bitsJson value.«io_perf_14_value».toNat), ("io_perf_15_value", bitsJson value.«io_perf_15_value».toNat), ("io_perf_16_value", bitsJson value.«io_perf_16_value».toNat), ("io_perf_17_value", bitsJson value.«io_perf_17_value».toNat), ("io_perf_18_value", bitsJson value.«io_perf_18_value».toNat), ("io_perf_1_value", bitsJson value.«io_perf_1_value».toNat), ("io_perf_2_value", bitsJson value.«io_perf_2_value».toNat), ("io_perf_3_value", bitsJson value.«io_perf_3_value».toNat), ("io_perf_4_value", bitsJson value.«io_perf_4_value».toNat), ("io_perf_5_value", bitsJson value.«io_perf_5_value».toNat), ("io_perf_6_value", bitsJson value.«io_perf_6_value».toNat), ("io_perf_7_value", bitsJson value.«io_perf_7_value».toNat), ("io_perf_8_value", bitsJson value.«io_perf_8_value».toNat), ("io_perf_9_value", bitsJson value.«io_perf_9_value».toNat), ("io_wfi_wfiSafe", bitsJson value.«io_wfi_wfiSafe».toNat)]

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
