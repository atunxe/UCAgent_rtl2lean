import «PTWFilterEntry»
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
  initial : BitVec 705 := 0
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

def inputWidth : Nat := 436
def freeInitialBits : Nat := 705
def initialFromWord (word : Nat) : BitVec 705 := BitVec.ofNat _ (word)
def inputFromWord (word : Nat) : Model.Inputs := {
  «io_csr_hgatp_vmid» := BitVec.ofNat _ (word >>> 0)
  «io_csr_satp_asid» := BitVec.ofNat _ (word >>> 16)
  «io_csr_vsatp_asid» := BitVec.ofNat _ (word >>> 32)
  «io_fastResp_bits_s1_addr_low» := BitVec.ofNat _ (word >>> 48)
  «io_fastResp_bits_s1_entry_tag» := BitVec.ofNat _ (word >>> 51)
  «io_fastResp_bits_s2_entry_tag» := BitVec.ofNat _ (word >>> 86)
  «io_fastResp_bits_s2xlate» := BitVec.ofNat _ (word >>> 124)
  «io_fastResp_valid» := BitVec.ofNat _ (word >>> 126)
  «io_flush» := BitVec.ofNat _ (word >>> 127)
  «io_ptw_req_0_ready» := BitVec.ofNat _ (word >>> 128)
  «io_ptw_resp_bits_s1_addr_low» := BitVec.ofNat _ (word >>> 129)
  «io_ptw_resp_bits_s1_entry_asid» := BitVec.ofNat _ (word >>> 132)
  «io_ptw_resp_bits_s1_entry_level» := BitVec.ofNat _ (word >>> 148)
  «io_ptw_resp_bits_s1_entry_n» := BitVec.ofNat _ (word >>> 150)
  «io_ptw_resp_bits_s1_entry_perm_g» := BitVec.ofNat _ (word >>> 151)
  «io_ptw_resp_bits_s1_entry_tag» := BitVec.ofNat _ (word >>> 152)
  «io_ptw_resp_bits_s1_entry_vmid» := BitVec.ofNat _ (word >>> 187)
  «io_ptw_resp_bits_s1_valididx_0» := BitVec.ofNat _ (word >>> 201)
  «io_ptw_resp_bits_s1_valididx_1» := BitVec.ofNat _ (word >>> 202)
  «io_ptw_resp_bits_s1_valididx_2» := BitVec.ofNat _ (word >>> 203)
  «io_ptw_resp_bits_s1_valididx_3» := BitVec.ofNat _ (word >>> 204)
  «io_ptw_resp_bits_s1_valididx_4» := BitVec.ofNat _ (word >>> 205)
  «io_ptw_resp_bits_s1_valididx_5» := BitVec.ofNat _ (word >>> 206)
  «io_ptw_resp_bits_s1_valididx_6» := BitVec.ofNat _ (word >>> 207)
  «io_ptw_resp_bits_s1_valididx_7» := BitVec.ofNat _ (word >>> 208)
  «io_ptw_resp_bits_s2_entry_level» := BitVec.ofNat _ (word >>> 209)
  «io_ptw_resp_bits_s2_entry_n» := BitVec.ofNat _ (word >>> 211)
  «io_ptw_resp_bits_s2_entry_tag» := BitVec.ofNat _ (word >>> 212)
  «io_ptw_resp_bits_s2_entry_vmid» := BitVec.ofNat _ (word >>> 250)
  «io_ptw_resp_bits_s2xlate» := BitVec.ofNat _ (word >>> 264)
  «io_ptw_resp_valid» := BitVec.ofNat _ (word >>> 266)
  «io_tlb_req_0_bits_getGpa» := BitVec.ofNat _ (word >>> 267)
  «io_tlb_req_0_bits_s2xlate» := BitVec.ofNat _ (word >>> 268)
  «io_tlb_req_0_bits_vpn» := BitVec.ofNat _ (word >>> 270)
  «io_tlb_req_0_valid» := BitVec.ofNat _ (word >>> 308)
  «io_tlb_req_1_bits_getGpa» := BitVec.ofNat _ (word >>> 309)
  «io_tlb_req_1_bits_s2xlate» := BitVec.ofNat _ (word >>> 310)
  «io_tlb_req_1_bits_vpn» := BitVec.ofNat _ (word >>> 312)
  «io_tlb_req_1_valid» := BitVec.ofNat _ (word >>> 350)
  «io_tlb_req_2_bits_getGpa» := BitVec.ofNat _ (word >>> 351)
  «io_tlb_req_2_bits_s2xlate» := BitVec.ofNat _ (word >>> 352)
  «io_tlb_req_2_bits_vpn» := BitVec.ofNat _ (word >>> 354)
  «io_tlb_req_2_valid» := BitVec.ofNat _ (word >>> 392)
  «io_tlb_req_3_bits_getGpa» := BitVec.ofNat _ (word >>> 393)
  «io_tlb_req_3_bits_s2xlate» := BitVec.ofNat _ (word >>> 394)
  «io_tlb_req_3_bits_vpn» := BitVec.ofNat _ (word >>> 396)
  «io_tlb_req_3_valid» := BitVec.ofNat _ (word >>> 434)
  «reset» := BitVec.ofNat _ (word >>> 435)
}
def inputJson (value : Model.Inputs) : Json := Json.mkObj [("io_csr_hgatp_vmid", bitsJson value.«io_csr_hgatp_vmid».toNat), ("io_csr_satp_asid", bitsJson value.«io_csr_satp_asid».toNat), ("io_csr_vsatp_asid", bitsJson value.«io_csr_vsatp_asid».toNat), ("io_fastResp_bits_s1_addr_low", bitsJson value.«io_fastResp_bits_s1_addr_low».toNat), ("io_fastResp_bits_s1_entry_tag", bitsJson value.«io_fastResp_bits_s1_entry_tag».toNat), ("io_fastResp_bits_s2_entry_tag", bitsJson value.«io_fastResp_bits_s2_entry_tag».toNat), ("io_fastResp_bits_s2xlate", bitsJson value.«io_fastResp_bits_s2xlate».toNat), ("io_fastResp_valid", bitsJson value.«io_fastResp_valid».toNat), ("io_flush", bitsJson value.«io_flush».toNat), ("io_ptw_req_0_ready", bitsJson value.«io_ptw_req_0_ready».toNat), ("io_ptw_resp_bits_s1_addr_low", bitsJson value.«io_ptw_resp_bits_s1_addr_low».toNat), ("io_ptw_resp_bits_s1_entry_asid", bitsJson value.«io_ptw_resp_bits_s1_entry_asid».toNat), ("io_ptw_resp_bits_s1_entry_level", bitsJson value.«io_ptw_resp_bits_s1_entry_level».toNat), ("io_ptw_resp_bits_s1_entry_n", bitsJson value.«io_ptw_resp_bits_s1_entry_n».toNat), ("io_ptw_resp_bits_s1_entry_perm_g", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_g».toNat), ("io_ptw_resp_bits_s1_entry_tag", bitsJson value.«io_ptw_resp_bits_s1_entry_tag».toNat), ("io_ptw_resp_bits_s1_entry_vmid", bitsJson value.«io_ptw_resp_bits_s1_entry_vmid».toNat), ("io_ptw_resp_bits_s1_valididx_0", bitsJson value.«io_ptw_resp_bits_s1_valididx_0».toNat), ("io_ptw_resp_bits_s1_valididx_1", bitsJson value.«io_ptw_resp_bits_s1_valididx_1».toNat), ("io_ptw_resp_bits_s1_valididx_2", bitsJson value.«io_ptw_resp_bits_s1_valididx_2».toNat), ("io_ptw_resp_bits_s1_valididx_3", bitsJson value.«io_ptw_resp_bits_s1_valididx_3».toNat), ("io_ptw_resp_bits_s1_valididx_4", bitsJson value.«io_ptw_resp_bits_s1_valididx_4».toNat), ("io_ptw_resp_bits_s1_valididx_5", bitsJson value.«io_ptw_resp_bits_s1_valididx_5».toNat), ("io_ptw_resp_bits_s1_valididx_6", bitsJson value.«io_ptw_resp_bits_s1_valididx_6».toNat), ("io_ptw_resp_bits_s1_valididx_7", bitsJson value.«io_ptw_resp_bits_s1_valididx_7».toNat), ("io_ptw_resp_bits_s2_entry_level", bitsJson value.«io_ptw_resp_bits_s2_entry_level».toNat), ("io_ptw_resp_bits_s2_entry_n", bitsJson value.«io_ptw_resp_bits_s2_entry_n».toNat), ("io_ptw_resp_bits_s2_entry_tag", bitsJson value.«io_ptw_resp_bits_s2_entry_tag».toNat), ("io_ptw_resp_bits_s2_entry_vmid", bitsJson value.«io_ptw_resp_bits_s2_entry_vmid».toNat), ("io_ptw_resp_bits_s2xlate", bitsJson value.«io_ptw_resp_bits_s2xlate».toNat), ("io_ptw_resp_valid", bitsJson value.«io_ptw_resp_valid».toNat), ("io_tlb_req_0_bits_getGpa", bitsJson value.«io_tlb_req_0_bits_getGpa».toNat), ("io_tlb_req_0_bits_s2xlate", bitsJson value.«io_tlb_req_0_bits_s2xlate».toNat), ("io_tlb_req_0_bits_vpn", bitsJson value.«io_tlb_req_0_bits_vpn».toNat), ("io_tlb_req_0_valid", bitsJson value.«io_tlb_req_0_valid».toNat), ("io_tlb_req_1_bits_getGpa", bitsJson value.«io_tlb_req_1_bits_getGpa».toNat), ("io_tlb_req_1_bits_s2xlate", bitsJson value.«io_tlb_req_1_bits_s2xlate».toNat), ("io_tlb_req_1_bits_vpn", bitsJson value.«io_tlb_req_1_bits_vpn».toNat), ("io_tlb_req_1_valid", bitsJson value.«io_tlb_req_1_valid».toNat), ("io_tlb_req_2_bits_getGpa", bitsJson value.«io_tlb_req_2_bits_getGpa».toNat), ("io_tlb_req_2_bits_s2xlate", bitsJson value.«io_tlb_req_2_bits_s2xlate».toNat), ("io_tlb_req_2_bits_vpn", bitsJson value.«io_tlb_req_2_bits_vpn».toNat), ("io_tlb_req_2_valid", bitsJson value.«io_tlb_req_2_valid».toNat), ("io_tlb_req_3_bits_getGpa", bitsJson value.«io_tlb_req_3_bits_getGpa».toNat), ("io_tlb_req_3_bits_s2xlate", bitsJson value.«io_tlb_req_3_bits_s2xlate».toNat), ("io_tlb_req_3_bits_vpn", bitsJson value.«io_tlb_req_3_bits_vpn».toNat), ("io_tlb_req_3_valid", bitsJson value.«io_tlb_req_3_valid».toNat), ("reset", bitsJson value.«reset».toNat)]
def outputJson (value : Model.Outputs) : Json := Json.mkObj [("io_fastHint_bits_id", bitsJson value.«io_fastHint_bits_id».toNat), ("io_fastHint_valid", bitsJson value.«io_fastHint_valid».toNat), ("io_getGpa", bitsJson value.«io_getGpa».toNat), ("io_hint_req_0_full", bitsJson value.«io_hint_req_0_full».toNat), ("io_hint_req_0_id", bitsJson value.«io_hint_req_0_id».toNat), ("io_hint_req_1_full", bitsJson value.«io_hint_req_1_full».toNat), ("io_hint_req_1_id", bitsJson value.«io_hint_req_1_id».toNat), ("io_hint_req_2_full", bitsJson value.«io_hint_req_2_full».toNat), ("io_hint_req_2_id", bitsJson value.«io_hint_req_2_id».toNat), ("io_hint_resp_bits_id", bitsJson value.«io_hint_resp_bits_id».toNat), ("io_hint_resp_bits_replay_all", bitsJson value.«io_hint_resp_bits_replay_all».toNat), ("io_hint_resp_valid", bitsJson value.«io_hint_resp_valid».toNat), ("io_ptw_req_0_bits_s2xlate", bitsJson value.«io_ptw_req_0_bits_s2xlate».toNat), ("io_ptw_req_0_bits_vpn", bitsJson value.«io_ptw_req_0_bits_vpn».toNat), ("io_ptw_req_0_valid", bitsJson value.«io_ptw_req_0_valid».toNat), ("io_refill", bitsJson value.«io_refill».toNat)]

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
