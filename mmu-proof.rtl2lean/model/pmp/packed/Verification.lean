import «Pack»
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
  initial : BitVec 6600 := 0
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

def inputWidth : Nat := 78
def freeInitialBits : Nat := 6600
def initialFromWord (word : Nat) : BitVec 6600 := BitVec.ofNat _ (word)
def inputFromWord (word : Nat) : Model.Inputs := {
  «io_distribute_csr_w_bits_addr» := BitVec.ofNat _ (word >>> 0)
  «io_distribute_csr_w_bits_data» := BitVec.ofNat _ (word >>> 12)
  «io_distribute_csr_w_valid» := BitVec.ofNat _ (word >>> 76)
  «reset» := BitVec.ofNat _ (word >>> 77)
}
def inputJson (value : Model.Inputs) : Json := Json.mkObj [("io_distribute_csr_w_bits_addr", bitsJson value.«io_distribute_csr_w_bits_addr».toNat), ("io_distribute_csr_w_bits_data", bitsJson value.«io_distribute_csr_w_bits_data».toNat), ("io_distribute_csr_w_valid", bitsJson value.«io_distribute_csr_w_valid».toNat), ("reset", bitsJson value.«reset».toNat)]
def outputJson (value : Model.Outputs) : Json := Json.mkObj [("entry0", bitsJson value.«entry0».toNat), ("entry1", bitsJson value.«entry1».toNat), ("entry10", bitsJson value.«entry10».toNat), ("entry11", bitsJson value.«entry11».toNat), ("entry12", bitsJson value.«entry12».toNat), ("entry13", bitsJson value.«entry13».toNat), ("entry14", bitsJson value.«entry14».toNat), ("entry15", bitsJson value.«entry15».toNat), ("entry16", bitsJson value.«entry16».toNat), ("entry17", bitsJson value.«entry17».toNat), ("entry18", bitsJson value.«entry18».toNat), ("entry19", bitsJson value.«entry19».toNat), ("entry2", bitsJson value.«entry2».toNat), ("entry20", bitsJson value.«entry20».toNat), ("entry21", bitsJson value.«entry21».toNat), ("entry22", bitsJson value.«entry22».toNat), ("entry23", bitsJson value.«entry23».toNat), ("entry24", bitsJson value.«entry24».toNat), ("entry25", bitsJson value.«entry25».toNat), ("entry26", bitsJson value.«entry26».toNat), ("entry27", bitsJson value.«entry27».toNat), ("entry28", bitsJson value.«entry28».toNat), ("entry29", bitsJson value.«entry29».toNat), ("entry3", bitsJson value.«entry3».toNat), ("entry30", bitsJson value.«entry30».toNat), ("entry31", bitsJson value.«entry31».toNat), ("entry32", bitsJson value.«entry32».toNat), ("entry33", bitsJson value.«entry33».toNat), ("entry34", bitsJson value.«entry34».toNat), ("entry35", bitsJson value.«entry35».toNat), ("entry36", bitsJson value.«entry36».toNat), ("entry37", bitsJson value.«entry37».toNat), ("entry38", bitsJson value.«entry38».toNat), ("entry39", bitsJson value.«entry39».toNat), ("entry4", bitsJson value.«entry4».toNat), ("entry40", bitsJson value.«entry40».toNat), ("entry41", bitsJson value.«entry41».toNat), ("entry42", bitsJson value.«entry42».toNat), ("entry43", bitsJson value.«entry43».toNat), ("entry44", bitsJson value.«entry44».toNat), ("entry45", bitsJson value.«entry45».toNat), ("entry46", bitsJson value.«entry46».toNat), ("entry47", bitsJson value.«entry47».toNat), ("entry48", bitsJson value.«entry48».toNat), ("entry49", bitsJson value.«entry49».toNat), ("entry5", bitsJson value.«entry5».toNat), ("entry50", bitsJson value.«entry50».toNat), ("entry51", bitsJson value.«entry51».toNat), ("entry52", bitsJson value.«entry52».toNat), ("entry53", bitsJson value.«entry53».toNat), ("entry54", bitsJson value.«entry54».toNat), ("entry55", bitsJson value.«entry55».toNat), ("entry56", bitsJson value.«entry56».toNat), ("entry57", bitsJson value.«entry57».toNat), ("entry58", bitsJson value.«entry58».toNat), ("entry59", bitsJson value.«entry59».toNat), ("entry6", bitsJson value.«entry6».toNat), ("entry60", bitsJson value.«entry60».toNat), ("entry61", bitsJson value.«entry61».toNat), ("entry62", bitsJson value.«entry62».toNat), ("entry63", bitsJson value.«entry63».toNat), ("entry7", bitsJson value.«entry7».toNat), ("entry8", bitsJson value.«entry8».toNat), ("entry9", bitsJson value.«entry9».toNat)]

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
