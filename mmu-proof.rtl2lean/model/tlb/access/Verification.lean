import «TlbAccessCheck»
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

def inputWidth : Nat := 34
def freeInitialBits : Nat := 0
def initialFromWord (_word : Nat) : BitVec 0 := BitVec.ofNat _ (0)
def inputFromWord (word : Nat) : Model.Inputs := {
  «io_in_gPbmt» := BitVec.ofNat _ (word >>> 0)
  «io_in_gPerm_a» := BitVec.ofNat _ (word >>> 2)
  «io_in_gPerm_af» := BitVec.ofNat _ (word >>> 3)
  «io_in_gPerm_d» := BitVec.ofNat _ (word >>> 4)
  «io_in_gPerm_pf» := BitVec.ofNat _ (word >>> 5)
  «io_in_gPerm_r» := BitVec.ofNat _ (word >>> 6)
  «io_in_gPerm_w» := BitVec.ofNat _ (word >>> 7)
  «io_in_gPerm_x» := BitVec.ofNat _ (word >>> 8)
  «io_in_info_cmd» := BitVec.ofNat _ (word >>> 9)
  «io_in_info_hlvx» := BitVec.ofNat _ (word >>> 12)
  «io_in_info_ifetch» := BitVec.ofNat _ (word >>> 13)
  «io_in_info_isHyper» := BitVec.ofNat _ (word >>> 14)
  «io_in_info_mode» := BitVec.ofNat _ (word >>> 15)
  «io_in_info_s1Mxr» := BitVec.ofNat _ (word >>> 17)
  «io_in_info_s2Mxr» := BitVec.ofNat _ (word >>> 18)
  «io_in_info_s2xlate» := BitVec.ofNat _ (word >>> 19)
  «io_in_info_sum» := BitVec.ofNat _ (word >>> 21)
  «io_in_info_translateEnable» := BitVec.ofNat _ (word >>> 22)
  «io_in_pbmt» := BitVec.ofNat _ (word >>> 23)
  «io_in_perm_a» := BitVec.ofNat _ (word >>> 25)
  «io_in_perm_af» := BitVec.ofNat _ (word >>> 26)
  «io_in_perm_d» := BitVec.ofNat _ (word >>> 27)
  «io_in_perm_pf» := BitVec.ofNat _ (word >>> 28)
  «io_in_perm_r» := BitVec.ofNat _ (word >>> 29)
  «io_in_perm_u» := BitVec.ofNat _ (word >>> 30)
  «io_in_perm_v» := BitVec.ofNat _ (word >>> 31)
  «io_in_perm_w» := BitVec.ofNat _ (word >>> 32)
  «io_in_perm_x» := BitVec.ofNat _ (word >>> 33)
}
def inputJson (value : Model.Inputs) : Json := Json.mkObj [("io_in_gPbmt", bitsJson value.«io_in_gPbmt».toNat), ("io_in_gPerm_a", bitsJson value.«io_in_gPerm_a».toNat), ("io_in_gPerm_af", bitsJson value.«io_in_gPerm_af».toNat), ("io_in_gPerm_d", bitsJson value.«io_in_gPerm_d».toNat), ("io_in_gPerm_pf", bitsJson value.«io_in_gPerm_pf».toNat), ("io_in_gPerm_r", bitsJson value.«io_in_gPerm_r».toNat), ("io_in_gPerm_w", bitsJson value.«io_in_gPerm_w».toNat), ("io_in_gPerm_x", bitsJson value.«io_in_gPerm_x».toNat), ("io_in_info_cmd", bitsJson value.«io_in_info_cmd».toNat), ("io_in_info_hlvx", bitsJson value.«io_in_info_hlvx».toNat), ("io_in_info_ifetch", bitsJson value.«io_in_info_ifetch».toNat), ("io_in_info_isHyper", bitsJson value.«io_in_info_isHyper».toNat), ("io_in_info_mode", bitsJson value.«io_in_info_mode».toNat), ("io_in_info_s1Mxr", bitsJson value.«io_in_info_s1Mxr».toNat), ("io_in_info_s2Mxr", bitsJson value.«io_in_info_s2Mxr».toNat), ("io_in_info_s2xlate", bitsJson value.«io_in_info_s2xlate».toNat), ("io_in_info_sum", bitsJson value.«io_in_info_sum».toNat), ("io_in_info_translateEnable", bitsJson value.«io_in_info_translateEnable».toNat), ("io_in_pbmt", bitsJson value.«io_in_pbmt».toNat), ("io_in_perm_a", bitsJson value.«io_in_perm_a».toNat), ("io_in_perm_af", bitsJson value.«io_in_perm_af».toNat), ("io_in_perm_d", bitsJson value.«io_in_perm_d».toNat), ("io_in_perm_pf", bitsJson value.«io_in_perm_pf».toNat), ("io_in_perm_r", bitsJson value.«io_in_perm_r».toNat), ("io_in_perm_u", bitsJson value.«io_in_perm_u».toNat), ("io_in_perm_v", bitsJson value.«io_in_perm_v».toNat), ("io_in_perm_w", bitsJson value.«io_in_perm_w».toNat), ("io_in_perm_x", bitsJson value.«io_in_perm_x».toNat)]
def outputJson (value : Model.Outputs) : Json := Json.mkObj [("io_out_excp_af_instr", bitsJson value.«io_out_excp_af_instr».toNat), ("io_out_excp_af_ld", bitsJson value.«io_out_excp_af_ld».toNat), ("io_out_excp_af_st", bitsJson value.«io_out_excp_af_st».toNat), ("io_out_excp_gpf_instr", bitsJson value.«io_out_excp_gpf_instr».toNat), ("io_out_excp_gpf_ld", bitsJson value.«io_out_excp_gpf_ld».toNat), ("io_out_excp_gpf_st", bitsJson value.«io_out_excp_gpf_st».toNat), ("io_out_excp_isHyper", bitsJson value.«io_out_excp_isHyper».toNat), ("io_out_excp_pf_instr", bitsJson value.«io_out_excp_pf_instr».toNat), ("io_out_excp_pf_ld", bitsJson value.«io_out_excp_pf_ld».toNat), ("io_out_excp_pf_st", bitsJson value.«io_out_excp_pf_st».toNat), ("io_out_isForVSnonLeafPTE", bitsJson value.«io_out_isForVSnonLeafPTE».toNat), ("io_out_pbmt", bitsJson value.«io_out_pbmt».toNat)]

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
