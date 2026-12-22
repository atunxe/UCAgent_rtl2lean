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

def inputWidth : Nat := 38
def freeInitialBits : Nat := 0
def initialFromWord (_word : Nat) : BitVec 0 := BitVec.ofNat _ (0)
def inputFromWord (word : Nat) : Model.Inputs := {
  «entries_0_af» := BitVec.ofNat _ (word >>> 0)
  «entries_0_cf» := BitVec.ofNat _ (word >>> 1)
  «entries_1_af» := BitVec.ofNat _ (word >>> 2)
  «entries_1_cf» := BitVec.ofNat _ (word >>> 3)
  «entries_2_af» := BitVec.ofNat _ (word >>> 4)
  «entries_2_cf» := BitVec.ofNat _ (word >>> 5)
  «entries_3_af» := BitVec.ofNat _ (word >>> 6)
  «entries_3_cf» := BitVec.ofNat _ (word >>> 7)
  «entries_4_af» := BitVec.ofNat _ (word >>> 8)
  «entries_4_cf» := BitVec.ofNat _ (word >>> 9)
  «entries_5_af» := BitVec.ofNat _ (word >>> 10)
  «entries_5_cf» := BitVec.ofNat _ (word >>> 11)
  «io_csr_mbmc_BME» := BitVec.ofNat _ (word >>> 12)
  «io_csr_mbmc_CMODE» := BitVec.ofNat _ (word >>> 13)
  «state_0» := BitVec.ofNat _ (word >>> 14)
  «state_1» := BitVec.ofNat _ (word >>> 18)
  «state_2» := BitVec.ofNat _ (word >>> 22)
  «state_3» := BitVec.ofNat _ (word >>> 26)
  «state_4» := BitVec.ofNat _ (word >>> 30)
  «state_5» := BitVec.ofNat _ (word >>> 34)
}
def inputJson (value : Model.Inputs) : Json := Json.mkObj [("entries_0_af", bitsJson value.«entries_0_af».toNat), ("entries_0_cf", bitsJson value.«entries_0_cf».toNat), ("entries_1_af", bitsJson value.«entries_1_af».toNat), ("entries_1_cf", bitsJson value.«entries_1_cf».toNat), ("entries_2_af", bitsJson value.«entries_2_af».toNat), ("entries_2_cf", bitsJson value.«entries_2_cf».toNat), ("entries_3_af", bitsJson value.«entries_3_af».toNat), ("entries_3_cf", bitsJson value.«entries_3_cf».toNat), ("entries_4_af", bitsJson value.«entries_4_af».toNat), ("entries_4_cf", bitsJson value.«entries_4_cf».toNat), ("entries_5_af", bitsJson value.«entries_5_af».toNat), ("entries_5_cf", bitsJson value.«entries_5_cf».toNat), ("io_csr_mbmc_BME", bitsJson value.«io_csr_mbmc_BME».toNat), ("io_csr_mbmc_CMODE", bitsJson value.«io_csr_mbmc_CMODE».toNat), ("state_0", bitsJson value.«state_0».toNat), ("state_1", bitsJson value.«state_1».toNat), ("state_2", bitsJson value.«state_2».toNat), ("state_3", bitsJson value.«state_3».toNat), ("state_4", bitsJson value.«state_4».toNat), ("state_5", bitsJson value.«state_5».toNat)]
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
