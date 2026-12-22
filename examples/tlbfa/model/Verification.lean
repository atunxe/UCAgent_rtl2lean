import «TLBFA»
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
  initial : BitVec 8003 := 0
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
def freeInitialBits : Nat := 8003
def initialFromWord (word : Nat) : BitVec 8003 := BitVec.ofNat _ (word)
def inputFromWord (word : Nat) : Model.Inputs := {
  «io_csr_hgatp_vmid» := BitVec.ofNat _ (word >>> 0)
  «io_csr_mbmc_BME» := BitVec.ofNat _ (word >>> 16)
  «io_csr_mbmc_CMODE» := BitVec.ofNat _ (word >>> 17)
  «io_csr_priv_fenceVirt» := BitVec.ofNat _ (word >>> 18)
  «io_csr_satp_asid» := BitVec.ofNat _ (word >>> 19)
  «io_csr_vsatp_asid» := BitVec.ofNat _ (word >>> 35)
  «io_r_req_0_bits_s2xlate» := BitVec.ofNat _ (word >>> 51)
  «io_r_req_0_bits_vpn» := BitVec.ofNat _ (word >>> 53)
  «io_r_req_0_valid» := BitVec.ofNat _ (word >>> 91)
  «io_sfence_bits_addr» := BitVec.ofNat _ (word >>> 92)
  «io_sfence_bits_hg» := BitVec.ofNat _ (word >>> 142)
  «io_sfence_bits_hv» := BitVec.ofNat _ (word >>> 143)
  «io_sfence_bits_id» := BitVec.ofNat _ (word >>> 144)
  «io_sfence_bits_rs1» := BitVec.ofNat _ (word >>> 160)
  «io_sfence_bits_rs2» := BitVec.ofNat _ (word >>> 161)
  «io_sfence_valid» := BitVec.ofNat _ (word >>> 162)
  «io_w_bits_data_s1_af» := BitVec.ofNat _ (word >>> 163)
  «io_w_bits_data_s1_entry_asid» := BitVec.ofNat _ (word >>> 164)
  «io_w_bits_data_s1_entry_level» := BitVec.ofNat _ (word >>> 180)
  «io_w_bits_data_s1_entry_n» := BitVec.ofNat _ (word >>> 182)
  «io_w_bits_data_s1_entry_pbmt» := BitVec.ofNat _ (word >>> 183)
  «io_w_bits_data_s1_entry_perm_a» := BitVec.ofNat _ (word >>> 185)
  «io_w_bits_data_s1_entry_perm_d» := BitVec.ofNat _ (word >>> 186)
  «io_w_bits_data_s1_entry_perm_g» := BitVec.ofNat _ (word >>> 187)
  «io_w_bits_data_s1_entry_perm_r» := BitVec.ofNat _ (word >>> 188)
  «io_w_bits_data_s1_entry_perm_u» := BitVec.ofNat _ (word >>> 189)
  «io_w_bits_data_s1_entry_perm_w» := BitVec.ofNat _ (word >>> 190)
  «io_w_bits_data_s1_entry_perm_x» := BitVec.ofNat _ (word >>> 191)
  «io_w_bits_data_s1_entry_ppn» := BitVec.ofNat _ (word >>> 192)
  «io_w_bits_data_s1_entry_tag» := BitVec.ofNat _ (word >>> 233)
  «io_w_bits_data_s1_entry_v» := BitVec.ofNat _ (word >>> 268)
  «io_w_bits_data_s1_entry_vmid» := BitVec.ofNat _ (word >>> 269)
  «io_w_bits_data_s1_pf» := BitVec.ofNat _ (word >>> 283)
  «io_w_bits_data_s1_ppn_low_0» := BitVec.ofNat _ (word >>> 284)
  «io_w_bits_data_s1_ppn_low_1» := BitVec.ofNat _ (word >>> 287)
  «io_w_bits_data_s1_ppn_low_2» := BitVec.ofNat _ (word >>> 290)
  «io_w_bits_data_s1_ppn_low_3» := BitVec.ofNat _ (word >>> 293)
  «io_w_bits_data_s1_ppn_low_4» := BitVec.ofNat _ (word >>> 296)
  «io_w_bits_data_s1_ppn_low_5» := BitVec.ofNat _ (word >>> 299)
  «io_w_bits_data_s1_ppn_low_6» := BitVec.ofNat _ (word >>> 302)
  «io_w_bits_data_s1_ppn_low_7» := BitVec.ofNat _ (word >>> 305)
  «io_w_bits_data_s1_pteidx_0» := BitVec.ofNat _ (word >>> 308)
  «io_w_bits_data_s1_pteidx_1» := BitVec.ofNat _ (word >>> 309)
  «io_w_bits_data_s1_pteidx_2» := BitVec.ofNat _ (word >>> 310)
  «io_w_bits_data_s1_pteidx_3» := BitVec.ofNat _ (word >>> 311)
  «io_w_bits_data_s1_pteidx_4» := BitVec.ofNat _ (word >>> 312)
  «io_w_bits_data_s1_pteidx_5» := BitVec.ofNat _ (word >>> 313)
  «io_w_bits_data_s1_pteidx_6» := BitVec.ofNat _ (word >>> 314)
  «io_w_bits_data_s1_pteidx_7» := BitVec.ofNat _ (word >>> 315)
  «io_w_bits_data_s1_valididx_0» := BitVec.ofNat _ (word >>> 316)
  «io_w_bits_data_s1_valididx_1» := BitVec.ofNat _ (word >>> 317)
  «io_w_bits_data_s1_valididx_2» := BitVec.ofNat _ (word >>> 318)
  «io_w_bits_data_s1_valididx_3» := BitVec.ofNat _ (word >>> 319)
  «io_w_bits_data_s1_valididx_4» := BitVec.ofNat _ (word >>> 320)
  «io_w_bits_data_s1_valididx_5» := BitVec.ofNat _ (word >>> 321)
  «io_w_bits_data_s1_valididx_6» := BitVec.ofNat _ (word >>> 322)
  «io_w_bits_data_s1_valididx_7» := BitVec.ofNat _ (word >>> 323)
  «io_w_bits_data_s2_entry_level» := BitVec.ofNat _ (word >>> 324)
  «io_w_bits_data_s2_entry_n» := BitVec.ofNat _ (word >>> 326)
  «io_w_bits_data_s2_entry_pbmt» := BitVec.ofNat _ (word >>> 327)
  «io_w_bits_data_s2_entry_perm_a» := BitVec.ofNat _ (word >>> 329)
  «io_w_bits_data_s2_entry_perm_d» := BitVec.ofNat _ (word >>> 330)
  «io_w_bits_data_s2_entry_perm_r» := BitVec.ofNat _ (word >>> 331)
  «io_w_bits_data_s2_entry_perm_w» := BitVec.ofNat _ (word >>> 332)
  «io_w_bits_data_s2_entry_perm_x» := BitVec.ofNat _ (word >>> 333)
  «io_w_bits_data_s2_entry_ppn» := BitVec.ofNat _ (word >>> 334)
  «io_w_bits_data_s2_entry_tag» := BitVec.ofNat _ (word >>> 372)
  «io_w_bits_data_s2_entry_vmid» := BitVec.ofNat _ (word >>> 410)
  «io_w_bits_data_s2_gaf» := BitVec.ofNat _ (word >>> 424)
  «io_w_bits_data_s2_gpf» := BitVec.ofNat _ (word >>> 425)
  «io_w_bits_data_s2xlate» := BitVec.ofNat _ (word >>> 426)
  «io_w_bits_wayIdx» := BitVec.ofNat _ (word >>> 428)
  «io_w_valid» := BitVec.ofNat _ (word >>> 434)
  «reset» := BitVec.ofNat _ (word >>> 435)
}
def inputJson (value : Model.Inputs) : Json := Json.mkObj [("io_csr_hgatp_vmid", bitsJson value.«io_csr_hgatp_vmid».toNat), ("io_csr_mbmc_BME", bitsJson value.«io_csr_mbmc_BME».toNat), ("io_csr_mbmc_CMODE", bitsJson value.«io_csr_mbmc_CMODE».toNat), ("io_csr_priv_fenceVirt", bitsJson value.«io_csr_priv_fenceVirt».toNat), ("io_csr_satp_asid", bitsJson value.«io_csr_satp_asid».toNat), ("io_csr_vsatp_asid", bitsJson value.«io_csr_vsatp_asid».toNat), ("io_r_req_0_bits_s2xlate", bitsJson value.«io_r_req_0_bits_s2xlate».toNat), ("io_r_req_0_bits_vpn", bitsJson value.«io_r_req_0_bits_vpn».toNat), ("io_r_req_0_valid", bitsJson value.«io_r_req_0_valid».toNat), ("io_sfence_bits_addr", bitsJson value.«io_sfence_bits_addr».toNat), ("io_sfence_bits_hg", bitsJson value.«io_sfence_bits_hg».toNat), ("io_sfence_bits_hv", bitsJson value.«io_sfence_bits_hv».toNat), ("io_sfence_bits_id", bitsJson value.«io_sfence_bits_id».toNat), ("io_sfence_bits_rs1", bitsJson value.«io_sfence_bits_rs1».toNat), ("io_sfence_bits_rs2", bitsJson value.«io_sfence_bits_rs2».toNat), ("io_sfence_valid", bitsJson value.«io_sfence_valid».toNat), ("io_w_bits_data_s1_af", bitsJson value.«io_w_bits_data_s1_af».toNat), ("io_w_bits_data_s1_entry_asid", bitsJson value.«io_w_bits_data_s1_entry_asid».toNat), ("io_w_bits_data_s1_entry_level", bitsJson value.«io_w_bits_data_s1_entry_level».toNat), ("io_w_bits_data_s1_entry_n", bitsJson value.«io_w_bits_data_s1_entry_n».toNat), ("io_w_bits_data_s1_entry_pbmt", bitsJson value.«io_w_bits_data_s1_entry_pbmt».toNat), ("io_w_bits_data_s1_entry_perm_a", bitsJson value.«io_w_bits_data_s1_entry_perm_a».toNat), ("io_w_bits_data_s1_entry_perm_d", bitsJson value.«io_w_bits_data_s1_entry_perm_d».toNat), ("io_w_bits_data_s1_entry_perm_g", bitsJson value.«io_w_bits_data_s1_entry_perm_g».toNat), ("io_w_bits_data_s1_entry_perm_r", bitsJson value.«io_w_bits_data_s1_entry_perm_r».toNat), ("io_w_bits_data_s1_entry_perm_u", bitsJson value.«io_w_bits_data_s1_entry_perm_u».toNat), ("io_w_bits_data_s1_entry_perm_w", bitsJson value.«io_w_bits_data_s1_entry_perm_w».toNat), ("io_w_bits_data_s1_entry_perm_x", bitsJson value.«io_w_bits_data_s1_entry_perm_x».toNat), ("io_w_bits_data_s1_entry_ppn", bitsJson value.«io_w_bits_data_s1_entry_ppn».toNat), ("io_w_bits_data_s1_entry_tag", bitsJson value.«io_w_bits_data_s1_entry_tag».toNat), ("io_w_bits_data_s1_entry_v", bitsJson value.«io_w_bits_data_s1_entry_v».toNat), ("io_w_bits_data_s1_entry_vmid", bitsJson value.«io_w_bits_data_s1_entry_vmid».toNat), ("io_w_bits_data_s1_pf", bitsJson value.«io_w_bits_data_s1_pf».toNat), ("io_w_bits_data_s1_ppn_low_0", bitsJson value.«io_w_bits_data_s1_ppn_low_0».toNat), ("io_w_bits_data_s1_ppn_low_1", bitsJson value.«io_w_bits_data_s1_ppn_low_1».toNat), ("io_w_bits_data_s1_ppn_low_2", bitsJson value.«io_w_bits_data_s1_ppn_low_2».toNat), ("io_w_bits_data_s1_ppn_low_3", bitsJson value.«io_w_bits_data_s1_ppn_low_3».toNat), ("io_w_bits_data_s1_ppn_low_4", bitsJson value.«io_w_bits_data_s1_ppn_low_4».toNat), ("io_w_bits_data_s1_ppn_low_5", bitsJson value.«io_w_bits_data_s1_ppn_low_5».toNat), ("io_w_bits_data_s1_ppn_low_6", bitsJson value.«io_w_bits_data_s1_ppn_low_6».toNat), ("io_w_bits_data_s1_ppn_low_7", bitsJson value.«io_w_bits_data_s1_ppn_low_7».toNat), ("io_w_bits_data_s1_pteidx_0", bitsJson value.«io_w_bits_data_s1_pteidx_0».toNat), ("io_w_bits_data_s1_pteidx_1", bitsJson value.«io_w_bits_data_s1_pteidx_1».toNat), ("io_w_bits_data_s1_pteidx_2", bitsJson value.«io_w_bits_data_s1_pteidx_2».toNat), ("io_w_bits_data_s1_pteidx_3", bitsJson value.«io_w_bits_data_s1_pteidx_3».toNat), ("io_w_bits_data_s1_pteidx_4", bitsJson value.«io_w_bits_data_s1_pteidx_4».toNat), ("io_w_bits_data_s1_pteidx_5", bitsJson value.«io_w_bits_data_s1_pteidx_5».toNat), ("io_w_bits_data_s1_pteidx_6", bitsJson value.«io_w_bits_data_s1_pteidx_6».toNat), ("io_w_bits_data_s1_pteidx_7", bitsJson value.«io_w_bits_data_s1_pteidx_7».toNat), ("io_w_bits_data_s1_valididx_0", bitsJson value.«io_w_bits_data_s1_valididx_0».toNat), ("io_w_bits_data_s1_valididx_1", bitsJson value.«io_w_bits_data_s1_valididx_1».toNat), ("io_w_bits_data_s1_valididx_2", bitsJson value.«io_w_bits_data_s1_valididx_2».toNat), ("io_w_bits_data_s1_valididx_3", bitsJson value.«io_w_bits_data_s1_valididx_3».toNat), ("io_w_bits_data_s1_valididx_4", bitsJson value.«io_w_bits_data_s1_valididx_4».toNat), ("io_w_bits_data_s1_valididx_5", bitsJson value.«io_w_bits_data_s1_valididx_5».toNat), ("io_w_bits_data_s1_valididx_6", bitsJson value.«io_w_bits_data_s1_valididx_6».toNat), ("io_w_bits_data_s1_valididx_7", bitsJson value.«io_w_bits_data_s1_valididx_7».toNat), ("io_w_bits_data_s2_entry_level", bitsJson value.«io_w_bits_data_s2_entry_level».toNat), ("io_w_bits_data_s2_entry_n", bitsJson value.«io_w_bits_data_s2_entry_n».toNat), ("io_w_bits_data_s2_entry_pbmt", bitsJson value.«io_w_bits_data_s2_entry_pbmt».toNat), ("io_w_bits_data_s2_entry_perm_a", bitsJson value.«io_w_bits_data_s2_entry_perm_a».toNat), ("io_w_bits_data_s2_entry_perm_d", bitsJson value.«io_w_bits_data_s2_entry_perm_d».toNat), ("io_w_bits_data_s2_entry_perm_r", bitsJson value.«io_w_bits_data_s2_entry_perm_r».toNat), ("io_w_bits_data_s2_entry_perm_w", bitsJson value.«io_w_bits_data_s2_entry_perm_w».toNat), ("io_w_bits_data_s2_entry_perm_x", bitsJson value.«io_w_bits_data_s2_entry_perm_x».toNat), ("io_w_bits_data_s2_entry_ppn", bitsJson value.«io_w_bits_data_s2_entry_ppn».toNat), ("io_w_bits_data_s2_entry_tag", bitsJson value.«io_w_bits_data_s2_entry_tag».toNat), ("io_w_bits_data_s2_entry_vmid", bitsJson value.«io_w_bits_data_s2_entry_vmid».toNat), ("io_w_bits_data_s2_gaf", bitsJson value.«io_w_bits_data_s2_gaf».toNat), ("io_w_bits_data_s2_gpf", bitsJson value.«io_w_bits_data_s2_gpf».toNat), ("io_w_bits_data_s2xlate", bitsJson value.«io_w_bits_data_s2xlate».toNat), ("io_w_bits_wayIdx", bitsJson value.«io_w_bits_wayIdx».toNat), ("io_w_valid", bitsJson value.«io_w_valid».toNat), ("reset", bitsJson value.«reset».toNat)]
def outputJson (value : Model.Outputs) : Json := Json.mkObj [("io_access_0_touch_ways_bits", bitsJson value.«io_access_0_touch_ways_bits».toNat), ("io_access_0_touch_ways_valid", bitsJson value.«io_access_0_touch_ways_valid».toNat), ("io_r_resp_0_bits_g_pbmt_0", bitsJson value.«io_r_resp_0_bits_g_pbmt_0».toNat), ("io_r_resp_0_bits_g_perm_0_a", bitsJson value.«io_r_resp_0_bits_g_perm_0_a».toNat), ("io_r_resp_0_bits_g_perm_0_af", bitsJson value.«io_r_resp_0_bits_g_perm_0_af».toNat), ("io_r_resp_0_bits_g_perm_0_d", bitsJson value.«io_r_resp_0_bits_g_perm_0_d».toNat), ("io_r_resp_0_bits_g_perm_0_pf", bitsJson value.«io_r_resp_0_bits_g_perm_0_pf».toNat), ("io_r_resp_0_bits_g_perm_0_r", bitsJson value.«io_r_resp_0_bits_g_perm_0_r».toNat), ("io_r_resp_0_bits_g_perm_0_w", bitsJson value.«io_r_resp_0_bits_g_perm_0_w».toNat), ("io_r_resp_0_bits_g_perm_0_x", bitsJson value.«io_r_resp_0_bits_g_perm_0_x».toNat), ("io_r_resp_0_bits_hit", bitsJson value.«io_r_resp_0_bits_hit».toNat), ("io_r_resp_0_bits_pbmt_0", bitsJson value.«io_r_resp_0_bits_pbmt_0».toNat), ("io_r_resp_0_bits_perm_0_a", bitsJson value.«io_r_resp_0_bits_perm_0_a».toNat), ("io_r_resp_0_bits_perm_0_af", bitsJson value.«io_r_resp_0_bits_perm_0_af».toNat), ("io_r_resp_0_bits_perm_0_d", bitsJson value.«io_r_resp_0_bits_perm_0_d».toNat), ("io_r_resp_0_bits_perm_0_pf", bitsJson value.«io_r_resp_0_bits_perm_0_pf».toNat), ("io_r_resp_0_bits_perm_0_r", bitsJson value.«io_r_resp_0_bits_perm_0_r».toNat), ("io_r_resp_0_bits_perm_0_u", bitsJson value.«io_r_resp_0_bits_perm_0_u».toNat), ("io_r_resp_0_bits_perm_0_v", bitsJson value.«io_r_resp_0_bits_perm_0_v».toNat), ("io_r_resp_0_bits_perm_0_w", bitsJson value.«io_r_resp_0_bits_perm_0_w».toNat), ("io_r_resp_0_bits_perm_0_x", bitsJson value.«io_r_resp_0_bits_perm_0_x».toNat), ("io_r_resp_0_bits_ppn_0", bitsJson value.«io_r_resp_0_bits_ppn_0».toNat), ("io_r_resp_0_bits_s2xlate_0", bitsJson value.«io_r_resp_0_bits_s2xlate_0».toNat)]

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
