import «Control»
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

def inputWidth : Nat := 32
def freeInitialBits : Nat := 0
def initialFromWord (_word : Nat) : BitVec 0 := BitVec.ofNat _ (0)
def inputFromWord (word : Nat) : Model.Inputs := {
  «_GEN_3» := BitVec.ofNat _ (word >>> 0)
  «_GEN_4» := BitVec.ofNat _ (word >>> 3)
  «bd_req» := BitVec.ofNat _ (word >>> 7)
  «hitVec_0» := BitVec.ofNat _ (word >>> 8)
  «hitVec_1» := BitVec.ofNat _ (word >>> 9)
  «hitVec_2» := BitVec.ofNat _ (word >>> 10)
  «hitVec_3» := BitVec.ofNat _ (word >>> 11)
  «io_broadcast_ram_hold» := BitVec.ofNat _ (word >>> 12)
  «io_csr_hgatp_changed» := BitVec.ofNat _ (word >>> 13)
  «io_csr_mbmc_BCLEAR» := BitVec.ofNat _ (word >>> 14)
  «io_csr_priv_virt_changed» := BitVec.ofNat _ (word >>> 15)
  «io_csr_satp_changed» := BitVec.ofNat _ (word >>> 16)
  «io_csr_vsatp_changed» := BitVec.ofNat _ (word >>> 17)
  «io_r_req_valid» := BitVec.ofNat _ (word >>> 18)
  «io_refill_valid» := BitVec.ofNat _ (word >>> 19)
  «io_req_valid» := BitVec.ofNat _ (word >>> 20)
  «io_resp_ready» := BitVec.ofNat _ (word >>> 21)
  «io_sfence_valid» := BitVec.ofNat _ (word >>> 22)
  «io_w_req_valid» := BitVec.ofNat _ (word >>> 23)
  «mbistBd_ack» := BitVec.ofNat _ (word >>> 24)
  «mbistBd_re» := BitVec.ofNat _ (word >>> 25)
  «mbistBd_we» := BitVec.ofNat _ (word >>> 26)
  «merged_bit» := BitVec.ofNat _ (word >>> 27)
  «reset» := BitVec.ofNat _ (word >>> 28)
  «te_cgen» := BitVec.ofNat _ (word >>> 29)
  «valid» := BitVec.ofNat _ (word >>> 30)
  «valid_1» := BitVec.ofNat _ (word >>> 31)
}
def inputJson (value : Model.Inputs) : Json := Json.mkObj [("_GEN_3", bitsJson value.«_GEN_3».toNat), ("_GEN_4", bitsJson value.«_GEN_4».toNat), ("bd_req", bitsJson value.«bd_req».toNat), ("hitVec_0", bitsJson value.«hitVec_0».toNat), ("hitVec_1", bitsJson value.«hitVec_1».toNat), ("hitVec_2", bitsJson value.«hitVec_2».toNat), ("hitVec_3", bitsJson value.«hitVec_3».toNat), ("io_broadcast_ram_hold", bitsJson value.«io_broadcast_ram_hold».toNat), ("io_csr_hgatp_changed", bitsJson value.«io_csr_hgatp_changed».toNat), ("io_csr_mbmc_BCLEAR", bitsJson value.«io_csr_mbmc_BCLEAR».toNat), ("io_csr_priv_virt_changed", bitsJson value.«io_csr_priv_virt_changed».toNat), ("io_csr_satp_changed", bitsJson value.«io_csr_satp_changed».toNat), ("io_csr_vsatp_changed", bitsJson value.«io_csr_vsatp_changed».toNat), ("io_r_req_valid", bitsJson value.«io_r_req_valid».toNat), ("io_refill_valid", bitsJson value.«io_refill_valid».toNat), ("io_req_valid", bitsJson value.«io_req_valid».toNat), ("io_resp_ready", bitsJson value.«io_resp_ready».toNat), ("io_sfence_valid", bitsJson value.«io_sfence_valid».toNat), ("io_w_req_valid", bitsJson value.«io_w_req_valid».toNat), ("mbistBd_ack", bitsJson value.«mbistBd_ack».toNat), ("mbistBd_re", bitsJson value.«mbistBd_re».toNat), ("mbistBd_we", bitsJson value.«mbistBd_we».toNat), ("merged_bit", bitsJson value.«merged_bit».toNat), ("reset", bitsJson value.«reset».toNat), ("te_cgen", bitsJson value.«te_cgen».toNat), ("valid", bitsJson value.«valid».toNat), ("valid_1", bitsJson value.«valid_1».toNat)]
def outputJson (value : Model.Outputs) : Json := Json.mkObj [("enable", bitsJson value.«enable».toNat), ("first", bitsJson value.«first».toNat), ("found", bitsJson value.«found».toNat), ("occupied", bitsJson value.«occupied».toNat), ("read_en", bitsJson value.«read_en».toNat), ("ready", bitsJson value.«ready».toNat), ("second", bitsJson value.«second».toNat), ("victim", bitsJson value.«victim».toNat), ("way", bitsJson value.«way».toNat), ("write_en", bitsJson value.«write_en».toNat)]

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
