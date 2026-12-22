import «Directed»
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
  initial : BitVec 591 := 0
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

private def freeChunk_0 : Array Nat := #[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 160, 161, 162, 163, 164, 165, 166, 167, 168, 169, 170, 171, 172, 173, 174, 175, 176, 177, 178, 179, 180, 181, 182, 183, 184, 185, 186, 187, 188, 189, 190, 191, 192, 193, 194, 195, 196, 197, 198, 199, 200, 201, 202, 203, 204, 205, 206, 207, 208, 209, 210, 211, 212, 213, 214, 215, 216, 217, 218, 219, 220, 221, 222, 223, 224, 225, 226, 227, 228, 229, 230, 231, 232, 233, 234, 235, 236, 237, 238, 239, 240, 241, 242, 243, 244, 245, 246, 247, 248, 249, 250, 251, 252, 253, 254, 255]

private def freeChunk_1 : Array Nat := #[256, 257, 258, 259, 260, 261, 262, 263, 264, 265, 266, 267, 268, 269, 270, 271, 272, 273, 274, 275, 276, 277, 278, 279, 280, 281, 282, 283, 284, 285, 286, 287, 288, 289, 290, 291, 292, 293, 294, 295, 296, 297, 298, 299, 300, 301, 302, 303, 304, 305, 306, 307, 308, 309, 310, 311, 312, 313, 314, 315, 316, 317, 318, 319, 320, 321, 322, 323, 324, 325, 326, 327, 328, 329, 330, 331, 332, 333, 334, 335, 336, 337, 338, 339, 340, 341, 342, 343, 344, 345, 346, 347, 348, 349, 350, 351, 352, 353, 354, 355, 356, 357, 358, 359, 360, 361, 362, 363, 364, 365, 366, 367, 368, 369, 370, 371, 372, 373, 374, 375, 376, 377, 378, 379, 380, 381, 382, 383, 384, 385, 386, 387, 388, 389, 390, 391, 392, 393, 394, 395, 396, 397, 398, 399, 400, 401, 402, 403, 404, 405, 406, 407, 408, 409, 410, 411, 412, 413, 414, 415, 416, 417, 418, 419, 420, 421, 422, 423, 424, 425, 426, 427, 428, 429, 430, 431, 432, 433, 434, 435, 436, 437, 438, 439, 440, 441, 442, 443, 444, 445, 446, 447, 448, 449, 450, 451, 452, 453, 454, 455, 456, 457, 458, 459, 460, 461, 462, 463, 464, 465, 466, 467, 468, 469, 470, 471, 472, 473, 474, 475, 476, 477, 478, 479, 480, 481, 482, 483, 484, 485, 486, 487, 488, 489, 490, 491, 492, 493, 494, 495, 496, 497, 498, 499, 500, 501, 502, 503, 504, 505, 506, 507, 508, 509, 510, 511]

private def freeChunk_2 : Array Nat := #[512, 513, 514, 515, 516, 517, 518, 519, 520, 521, 522, 523, 524, 525, 526, 527, 528, 529, 530, 531, 532, 533, 534, 535, 536, 537, 538, 539, 540, 541, 542, 543, 544, 545, 546, 547, 548, 549, 550, 551, 552, 553, 554, 555, 556, 557, 558, 559, 560, 561, 563, 564, 565, 566, 567, 568, 569, 570, 571, 572, 573, 574, 575, 576, 577, 578, 579, 580, 581, 582, 583, 584, 585, 586, 587, 588, 589, 590]

def inputWidth : Nat := 184
def freeInitialBits : Nat := 590
def initialFromWord (word : Nat) : BitVec 591 := BitVec.ofNat _ (initialWordAt freeChunk_0 (word >>> 0) |||
    initialWordAt freeChunk_1 (word >>> 256) |||
    initialWordAt freeChunk_2 (word >>> 512))
def inputFromWord (word : Nat) : Model.Inputs := {
  «io_bitmap_req_ready» := BitVec.ofNat _ (word >>> 0)
  «io_bitmap_resp_bits_cf» := BitVec.ofNat _ (word >>> 1)
  «io_bitmap_resp_valid» := BitVec.ofNat _ (word >>> 2)
  «io_csr_hgatp_changed» := BitVec.ofNat _ (word >>> 3)
  «io_csr_hgatp_mode» := BitVec.ofNat _ (word >>> 4)
  «io_csr_mbmc_BME» := BitVec.ofNat _ (word >>> 8)
  «io_csr_priv_virt_changed» := BitVec.ofNat _ (word >>> 9)
  «io_csr_satp_changed» := BitVec.ofNat _ (word >>> 10)
  «io_csr_satp_mode» := BitVec.ofNat _ (word >>> 11)
  «io_csr_vsatp_changed» := BitVec.ofNat _ (word >>> 15)
  «io_csr_vsatp_mode» := BitVec.ofNat _ (word >>> 16)
  «io_hptw_req_ready» := BitVec.ofNat _ (word >>> 20)
  «io_hptw_resp_bits_h_resp_entry_perm_r» := BitVec.ofNat _ (word >>> 21)
  «io_hptw_resp_bits_h_resp_gaf» := BitVec.ofNat _ (word >>> 22)
  «io_hptw_resp_bits_h_resp_gpf» := BitVec.ofNat _ (word >>> 23)
  «io_hptw_resp_valid» := BitVec.ofNat _ (word >>> 24)
  «io_llptw_ready» := BitVec.ofNat _ (word >>> 25)
  «io_mem_req_ready» := BitVec.ofNat _ (word >>> 26)
  «io_mem_resp_bits» := BitVec.ofNat _ (word >>> 27)
  «io_mem_resp_valid» := BitVec.ofNat _ (word >>> 91)
  «io_pmp_resp_ld» := BitVec.ofNat _ (word >>> 92)
  «io_pmp_resp_mmio» := BitVec.ofNat _ (word >>> 93)
  «io_req_bits_l2Hit» := BitVec.ofNat _ (word >>> 94)
  «io_req_bits_l3Hit» := BitVec.ofNat _ (word >>> 95)
  «io_req_bits_req_info_s2xlate» := BitVec.ofNat _ (word >>> 96)
  «io_req_bits_req_info_source» := BitVec.ofNat _ (word >>> 98)
  «io_req_bits_req_info_vpn» := BitVec.ofNat _ (word >>> 100)
  «io_req_bits_stage1Hit» := BitVec.ofNat _ (word >>> 138)
  «io_req_bits_stage1_entry_0_level» := BitVec.ofNat _ (word >>> 139)
  «io_req_bits_stage1_entry_0_perm_a» := BitVec.ofNat _ (word >>> 141)
  «io_req_bits_stage1_entry_0_perm_r» := BitVec.ofNat _ (word >>> 142)
  «io_req_bits_stage1_entry_0_tag» := BitVec.ofNat _ (word >>> 143)
  «io_req_bits_stage1_entry_0_v» := BitVec.ofNat _ (word >>> 178)
  «io_req_bits_stage1_pteidx_0» := BitVec.ofNat _ (word >>> 179)
  «io_req_valid» := BitVec.ofNat _ (word >>> 180)
  «io_resp_ready» := BitVec.ofNat _ (word >>> 181)
  «io_sfence_valid» := BitVec.ofNat _ (word >>> 182)
  «reset» := BitVec.ofNat _ (word >>> 183)
}
def inputJson (value : Model.Inputs) : Json := Json.mkObj [("io_bitmap_req_ready", bitsJson value.«io_bitmap_req_ready».toNat), ("io_bitmap_resp_bits_cf", bitsJson value.«io_bitmap_resp_bits_cf».toNat), ("io_bitmap_resp_valid", bitsJson value.«io_bitmap_resp_valid».toNat), ("io_csr_hgatp_changed", bitsJson value.«io_csr_hgatp_changed».toNat), ("io_csr_hgatp_mode", bitsJson value.«io_csr_hgatp_mode».toNat), ("io_csr_mbmc_BME", bitsJson value.«io_csr_mbmc_BME».toNat), ("io_csr_priv_virt_changed", bitsJson value.«io_csr_priv_virt_changed».toNat), ("io_csr_satp_changed", bitsJson value.«io_csr_satp_changed».toNat), ("io_csr_satp_mode", bitsJson value.«io_csr_satp_mode».toNat), ("io_csr_vsatp_changed", bitsJson value.«io_csr_vsatp_changed».toNat), ("io_csr_vsatp_mode", bitsJson value.«io_csr_vsatp_mode».toNat), ("io_hptw_req_ready", bitsJson value.«io_hptw_req_ready».toNat), ("io_hptw_resp_bits_h_resp_entry_perm_r", bitsJson value.«io_hptw_resp_bits_h_resp_entry_perm_r».toNat), ("io_hptw_resp_bits_h_resp_gaf", bitsJson value.«io_hptw_resp_bits_h_resp_gaf».toNat), ("io_hptw_resp_bits_h_resp_gpf", bitsJson value.«io_hptw_resp_bits_h_resp_gpf».toNat), ("io_hptw_resp_valid", bitsJson value.«io_hptw_resp_valid».toNat), ("io_llptw_ready", bitsJson value.«io_llptw_ready».toNat), ("io_mem_req_ready", bitsJson value.«io_mem_req_ready».toNat), ("io_mem_resp_bits", bitsJson value.«io_mem_resp_bits».toNat), ("io_mem_resp_valid", bitsJson value.«io_mem_resp_valid».toNat), ("io_pmp_resp_ld", bitsJson value.«io_pmp_resp_ld».toNat), ("io_pmp_resp_mmio", bitsJson value.«io_pmp_resp_mmio».toNat), ("io_req_bits_l2Hit", bitsJson value.«io_req_bits_l2Hit».toNat), ("io_req_bits_l3Hit", bitsJson value.«io_req_bits_l3Hit».toNat), ("io_req_bits_req_info_s2xlate", bitsJson value.«io_req_bits_req_info_s2xlate».toNat), ("io_req_bits_req_info_source", bitsJson value.«io_req_bits_req_info_source».toNat), ("io_req_bits_req_info_vpn", bitsJson value.«io_req_bits_req_info_vpn».toNat), ("io_req_bits_stage1Hit", bitsJson value.«io_req_bits_stage1Hit».toNat), ("io_req_bits_stage1_entry_0_level", bitsJson value.«io_req_bits_stage1_entry_0_level».toNat), ("io_req_bits_stage1_entry_0_perm_a", bitsJson value.«io_req_bits_stage1_entry_0_perm_a».toNat), ("io_req_bits_stage1_entry_0_perm_r", bitsJson value.«io_req_bits_stage1_entry_0_perm_r».toNat), ("io_req_bits_stage1_entry_0_tag", bitsJson value.«io_req_bits_stage1_entry_0_tag».toNat), ("io_req_bits_stage1_entry_0_v", bitsJson value.«io_req_bits_stage1_entry_0_v».toNat), ("io_req_bits_stage1_pteidx_0", bitsJson value.«io_req_bits_stage1_pteidx_0».toNat), ("io_req_valid", bitsJson value.«io_req_valid».toNat), ("io_resp_ready", bitsJson value.«io_resp_ready».toNat), ("io_sfence_valid", bitsJson value.«io_sfence_valid».toNat), ("reset", bitsJson value.«reset».toNat)]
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
