import «PTW»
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
  initial : BitVec 1344 := 0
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

def inputWidth : Nat := 1494
def freeInitialBits : Nat := 1344
def initialFromWord (word : Nat) : BitVec 1344 := BitVec.ofNat _ (word)
def inputFromWord (word : Nat) : Model.Inputs := {
  «io_bitmap_req_ready» := BitVec.ofNat _ (word >>> 0)
  «io_bitmap_resp_bits_cf» := BitVec.ofNat _ (word >>> 1)
  «io_bitmap_resp_valid» := BitVec.ofNat _ (word >>> 2)
  «io_csr_hPBMTE» := BitVec.ofNat _ (word >>> 3)
  «io_csr_hgatp_changed» := BitVec.ofNat _ (word >>> 4)
  «io_csr_hgatp_mode» := BitVec.ofNat _ (word >>> 5)
  «io_csr_hgatp_vmid» := BitVec.ofNat _ (word >>> 9)
  «io_csr_mPBMTE» := BitVec.ofNat _ (word >>> 25)
  «io_csr_mbmc_BME» := BitVec.ofNat _ (word >>> 26)
  «io_csr_mbmc_CMODE» := BitVec.ofNat _ (word >>> 27)
  «io_csr_priv_virt_changed» := BitVec.ofNat _ (word >>> 28)
  «io_csr_satp_asid» := BitVec.ofNat _ (word >>> 29)
  «io_csr_satp_changed» := BitVec.ofNat _ (word >>> 45)
  «io_csr_satp_mode» := BitVec.ofNat _ (word >>> 46)
  «io_csr_satp_ppn» := BitVec.ofNat _ (word >>> 50)
  «io_csr_vsatp_asid» := BitVec.ofNat _ (word >>> 94)
  «io_csr_vsatp_changed» := BitVec.ofNat _ (word >>> 110)
  «io_csr_vsatp_mode» := BitVec.ofNat _ (word >>> 111)
  «io_csr_vsatp_ppn» := BitVec.ofNat _ (word >>> 115)
  «io_hptw_req_ready» := BitVec.ofNat _ (word >>> 159)
  «io_hptw_resp_bits_h_resp_entry_level» := BitVec.ofNat _ (word >>> 160)
  «io_hptw_resp_bits_h_resp_entry_n» := BitVec.ofNat _ (word >>> 162)
  «io_hptw_resp_bits_h_resp_entry_pbmt» := BitVec.ofNat _ (word >>> 163)
  «io_hptw_resp_bits_h_resp_entry_perm_a» := BitVec.ofNat _ (word >>> 165)
  «io_hptw_resp_bits_h_resp_entry_perm_d» := BitVec.ofNat _ (word >>> 166)
  «io_hptw_resp_bits_h_resp_entry_perm_r» := BitVec.ofNat _ (word >>> 167)
  «io_hptw_resp_bits_h_resp_entry_perm_w» := BitVec.ofNat _ (word >>> 168)
  «io_hptw_resp_bits_h_resp_entry_perm_x» := BitVec.ofNat _ (word >>> 169)
  «io_hptw_resp_bits_h_resp_entry_ppn» := BitVec.ofNat _ (word >>> 170)
  «io_hptw_resp_bits_h_resp_entry_tag» := BitVec.ofNat _ (word >>> 208)
  «io_hptw_resp_bits_h_resp_entry_vmid» := BitVec.ofNat _ (word >>> 246)
  «io_hptw_resp_bits_h_resp_gaf» := BitVec.ofNat _ (word >>> 260)
  «io_hptw_resp_bits_h_resp_gpf» := BitVec.ofNat _ (word >>> 261)
  «io_hptw_resp_valid» := BitVec.ofNat _ (word >>> 262)
  «io_llptw_ready» := BitVec.ofNat _ (word >>> 263)
  «io_mem_mask» := BitVec.ofNat _ (word >>> 264)
  «io_mem_req_ready» := BitVec.ofNat _ (word >>> 265)
  «io_mem_resp_bits» := BitVec.ofNat _ (word >>> 266)
  «io_mem_resp_valid» := BitVec.ofNat _ (word >>> 330)
  «io_pmp_resp_ld» := BitVec.ofNat _ (word >>> 331)
  «io_pmp_resp_mmio» := BitVec.ofNat _ (word >>> 332)
  «io_req_bits_bitmapCheck_SPlevel» := BitVec.ofNat _ (word >>> 333)
  «io_req_bits_bitmapCheck_jmp_bitmap_check» := BitVec.ofNat _ (word >>> 335)
  «io_req_bits_bitmapCheck_pte» := BitVec.ofNat _ (word >>> 336)
  «io_req_bits_l2Hit» := BitVec.ofNat _ (word >>> 400)
  «io_req_bits_l3Hit» := BitVec.ofNat _ (word >>> 401)
  «io_req_bits_ppn» := BitVec.ofNat _ (word >>> 402)
  «io_req_bits_req_info_s2xlate» := BitVec.ofNat _ (word >>> 446)
  «io_req_bits_req_info_source» := BitVec.ofNat _ (word >>> 448)
  «io_req_bits_req_info_vpn» := BitVec.ofNat _ (word >>> 450)
  «io_req_bits_stage1Hit» := BitVec.ofNat _ (word >>> 488)
  «io_req_bits_stage1_entry_0_asid» := BitVec.ofNat _ (word >>> 489)
  «io_req_bits_stage1_entry_0_cf» := BitVec.ofNat _ (word >>> 505)
  «io_req_bits_stage1_entry_0_level» := BitVec.ofNat _ (word >>> 506)
  «io_req_bits_stage1_entry_0_n» := BitVec.ofNat _ (word >>> 508)
  «io_req_bits_stage1_entry_0_pbmt» := BitVec.ofNat _ (word >>> 509)
  «io_req_bits_stage1_entry_0_perm_a» := BitVec.ofNat _ (word >>> 511)
  «io_req_bits_stage1_entry_0_perm_d» := BitVec.ofNat _ (word >>> 512)
  «io_req_bits_stage1_entry_0_perm_g» := BitVec.ofNat _ (word >>> 513)
  «io_req_bits_stage1_entry_0_perm_r» := BitVec.ofNat _ (word >>> 514)
  «io_req_bits_stage1_entry_0_perm_u» := BitVec.ofNat _ (word >>> 515)
  «io_req_bits_stage1_entry_0_perm_w» := BitVec.ofNat _ (word >>> 516)
  «io_req_bits_stage1_entry_0_perm_x» := BitVec.ofNat _ (word >>> 517)
  «io_req_bits_stage1_entry_0_pf» := BitVec.ofNat _ (word >>> 518)
  «io_req_bits_stage1_entry_0_ppn» := BitVec.ofNat _ (word >>> 519)
  «io_req_bits_stage1_entry_0_ppn_low» := BitVec.ofNat _ (word >>> 560)
  «io_req_bits_stage1_entry_0_tag» := BitVec.ofNat _ (word >>> 563)
  «io_req_bits_stage1_entry_0_v» := BitVec.ofNat _ (word >>> 598)
  «io_req_bits_stage1_entry_0_vmid» := BitVec.ofNat _ (word >>> 599)
  «io_req_bits_stage1_entry_1_asid» := BitVec.ofNat _ (word >>> 613)
  «io_req_bits_stage1_entry_1_cf» := BitVec.ofNat _ (word >>> 629)
  «io_req_bits_stage1_entry_1_level» := BitVec.ofNat _ (word >>> 630)
  «io_req_bits_stage1_entry_1_n» := BitVec.ofNat _ (word >>> 632)
  «io_req_bits_stage1_entry_1_pbmt» := BitVec.ofNat _ (word >>> 633)
  «io_req_bits_stage1_entry_1_perm_a» := BitVec.ofNat _ (word >>> 635)
  «io_req_bits_stage1_entry_1_perm_d» := BitVec.ofNat _ (word >>> 636)
  «io_req_bits_stage1_entry_1_perm_g» := BitVec.ofNat _ (word >>> 637)
  «io_req_bits_stage1_entry_1_perm_r» := BitVec.ofNat _ (word >>> 638)
  «io_req_bits_stage1_entry_1_perm_u» := BitVec.ofNat _ (word >>> 639)
  «io_req_bits_stage1_entry_1_perm_w» := BitVec.ofNat _ (word >>> 640)
  «io_req_bits_stage1_entry_1_perm_x» := BitVec.ofNat _ (word >>> 641)
  «io_req_bits_stage1_entry_1_pf» := BitVec.ofNat _ (word >>> 642)
  «io_req_bits_stage1_entry_1_ppn» := BitVec.ofNat _ (word >>> 643)
  «io_req_bits_stage1_entry_1_ppn_low» := BitVec.ofNat _ (word >>> 684)
  «io_req_bits_stage1_entry_1_tag» := BitVec.ofNat _ (word >>> 687)
  «io_req_bits_stage1_entry_1_v» := BitVec.ofNat _ (word >>> 722)
  «io_req_bits_stage1_entry_1_vmid» := BitVec.ofNat _ (word >>> 723)
  «io_req_bits_stage1_entry_2_asid» := BitVec.ofNat _ (word >>> 737)
  «io_req_bits_stage1_entry_2_cf» := BitVec.ofNat _ (word >>> 753)
  «io_req_bits_stage1_entry_2_level» := BitVec.ofNat _ (word >>> 754)
  «io_req_bits_stage1_entry_2_n» := BitVec.ofNat _ (word >>> 756)
  «io_req_bits_stage1_entry_2_pbmt» := BitVec.ofNat _ (word >>> 757)
  «io_req_bits_stage1_entry_2_perm_a» := BitVec.ofNat _ (word >>> 759)
  «io_req_bits_stage1_entry_2_perm_d» := BitVec.ofNat _ (word >>> 760)
  «io_req_bits_stage1_entry_2_perm_g» := BitVec.ofNat _ (word >>> 761)
  «io_req_bits_stage1_entry_2_perm_r» := BitVec.ofNat _ (word >>> 762)
  «io_req_bits_stage1_entry_2_perm_u» := BitVec.ofNat _ (word >>> 763)
  «io_req_bits_stage1_entry_2_perm_w» := BitVec.ofNat _ (word >>> 764)
  «io_req_bits_stage1_entry_2_perm_x» := BitVec.ofNat _ (word >>> 765)
  «io_req_bits_stage1_entry_2_pf» := BitVec.ofNat _ (word >>> 766)
  «io_req_bits_stage1_entry_2_ppn» := BitVec.ofNat _ (word >>> 767)
  «io_req_bits_stage1_entry_2_ppn_low» := BitVec.ofNat _ (word >>> 808)
  «io_req_bits_stage1_entry_2_tag» := BitVec.ofNat _ (word >>> 811)
  «io_req_bits_stage1_entry_2_v» := BitVec.ofNat _ (word >>> 846)
  «io_req_bits_stage1_entry_2_vmid» := BitVec.ofNat _ (word >>> 847)
  «io_req_bits_stage1_entry_3_asid» := BitVec.ofNat _ (word >>> 861)
  «io_req_bits_stage1_entry_3_cf» := BitVec.ofNat _ (word >>> 877)
  «io_req_bits_stage1_entry_3_level» := BitVec.ofNat _ (word >>> 878)
  «io_req_bits_stage1_entry_3_n» := BitVec.ofNat _ (word >>> 880)
  «io_req_bits_stage1_entry_3_pbmt» := BitVec.ofNat _ (word >>> 881)
  «io_req_bits_stage1_entry_3_perm_a» := BitVec.ofNat _ (word >>> 883)
  «io_req_bits_stage1_entry_3_perm_d» := BitVec.ofNat _ (word >>> 884)
  «io_req_bits_stage1_entry_3_perm_g» := BitVec.ofNat _ (word >>> 885)
  «io_req_bits_stage1_entry_3_perm_r» := BitVec.ofNat _ (word >>> 886)
  «io_req_bits_stage1_entry_3_perm_u» := BitVec.ofNat _ (word >>> 887)
  «io_req_bits_stage1_entry_3_perm_w» := BitVec.ofNat _ (word >>> 888)
  «io_req_bits_stage1_entry_3_perm_x» := BitVec.ofNat _ (word >>> 889)
  «io_req_bits_stage1_entry_3_pf» := BitVec.ofNat _ (word >>> 890)
  «io_req_bits_stage1_entry_3_ppn» := BitVec.ofNat _ (word >>> 891)
  «io_req_bits_stage1_entry_3_ppn_low» := BitVec.ofNat _ (word >>> 932)
  «io_req_bits_stage1_entry_3_tag» := BitVec.ofNat _ (word >>> 935)
  «io_req_bits_stage1_entry_3_v» := BitVec.ofNat _ (word >>> 970)
  «io_req_bits_stage1_entry_3_vmid» := BitVec.ofNat _ (word >>> 971)
  «io_req_bits_stage1_entry_4_asid» := BitVec.ofNat _ (word >>> 985)
  «io_req_bits_stage1_entry_4_cf» := BitVec.ofNat _ (word >>> 1001)
  «io_req_bits_stage1_entry_4_level» := BitVec.ofNat _ (word >>> 1002)
  «io_req_bits_stage1_entry_4_n» := BitVec.ofNat _ (word >>> 1004)
  «io_req_bits_stage1_entry_4_pbmt» := BitVec.ofNat _ (word >>> 1005)
  «io_req_bits_stage1_entry_4_perm_a» := BitVec.ofNat _ (word >>> 1007)
  «io_req_bits_stage1_entry_4_perm_d» := BitVec.ofNat _ (word >>> 1008)
  «io_req_bits_stage1_entry_4_perm_g» := BitVec.ofNat _ (word >>> 1009)
  «io_req_bits_stage1_entry_4_perm_r» := BitVec.ofNat _ (word >>> 1010)
  «io_req_bits_stage1_entry_4_perm_u» := BitVec.ofNat _ (word >>> 1011)
  «io_req_bits_stage1_entry_4_perm_w» := BitVec.ofNat _ (word >>> 1012)
  «io_req_bits_stage1_entry_4_perm_x» := BitVec.ofNat _ (word >>> 1013)
  «io_req_bits_stage1_entry_4_pf» := BitVec.ofNat _ (word >>> 1014)
  «io_req_bits_stage1_entry_4_ppn» := BitVec.ofNat _ (word >>> 1015)
  «io_req_bits_stage1_entry_4_ppn_low» := BitVec.ofNat _ (word >>> 1056)
  «io_req_bits_stage1_entry_4_tag» := BitVec.ofNat _ (word >>> 1059)
  «io_req_bits_stage1_entry_4_v» := BitVec.ofNat _ (word >>> 1094)
  «io_req_bits_stage1_entry_4_vmid» := BitVec.ofNat _ (word >>> 1095)
  «io_req_bits_stage1_entry_5_asid» := BitVec.ofNat _ (word >>> 1109)
  «io_req_bits_stage1_entry_5_cf» := BitVec.ofNat _ (word >>> 1125)
  «io_req_bits_stage1_entry_5_level» := BitVec.ofNat _ (word >>> 1126)
  «io_req_bits_stage1_entry_5_n» := BitVec.ofNat _ (word >>> 1128)
  «io_req_bits_stage1_entry_5_pbmt» := BitVec.ofNat _ (word >>> 1129)
  «io_req_bits_stage1_entry_5_perm_a» := BitVec.ofNat _ (word >>> 1131)
  «io_req_bits_stage1_entry_5_perm_d» := BitVec.ofNat _ (word >>> 1132)
  «io_req_bits_stage1_entry_5_perm_g» := BitVec.ofNat _ (word >>> 1133)
  «io_req_bits_stage1_entry_5_perm_r» := BitVec.ofNat _ (word >>> 1134)
  «io_req_bits_stage1_entry_5_perm_u» := BitVec.ofNat _ (word >>> 1135)
  «io_req_bits_stage1_entry_5_perm_w» := BitVec.ofNat _ (word >>> 1136)
  «io_req_bits_stage1_entry_5_perm_x» := BitVec.ofNat _ (word >>> 1137)
  «io_req_bits_stage1_entry_5_pf» := BitVec.ofNat _ (word >>> 1138)
  «io_req_bits_stage1_entry_5_ppn» := BitVec.ofNat _ (word >>> 1139)
  «io_req_bits_stage1_entry_5_ppn_low» := BitVec.ofNat _ (word >>> 1180)
  «io_req_bits_stage1_entry_5_tag» := BitVec.ofNat _ (word >>> 1183)
  «io_req_bits_stage1_entry_5_v» := BitVec.ofNat _ (word >>> 1218)
  «io_req_bits_stage1_entry_5_vmid» := BitVec.ofNat _ (word >>> 1219)
  «io_req_bits_stage1_entry_6_asid» := BitVec.ofNat _ (word >>> 1233)
  «io_req_bits_stage1_entry_6_cf» := BitVec.ofNat _ (word >>> 1249)
  «io_req_bits_stage1_entry_6_level» := BitVec.ofNat _ (word >>> 1250)
  «io_req_bits_stage1_entry_6_n» := BitVec.ofNat _ (word >>> 1252)
  «io_req_bits_stage1_entry_6_pbmt» := BitVec.ofNat _ (word >>> 1253)
  «io_req_bits_stage1_entry_6_perm_a» := BitVec.ofNat _ (word >>> 1255)
  «io_req_bits_stage1_entry_6_perm_d» := BitVec.ofNat _ (word >>> 1256)
  «io_req_bits_stage1_entry_6_perm_g» := BitVec.ofNat _ (word >>> 1257)
  «io_req_bits_stage1_entry_6_perm_r» := BitVec.ofNat _ (word >>> 1258)
  «io_req_bits_stage1_entry_6_perm_u» := BitVec.ofNat _ (word >>> 1259)
  «io_req_bits_stage1_entry_6_perm_w» := BitVec.ofNat _ (word >>> 1260)
  «io_req_bits_stage1_entry_6_perm_x» := BitVec.ofNat _ (word >>> 1261)
  «io_req_bits_stage1_entry_6_pf» := BitVec.ofNat _ (word >>> 1262)
  «io_req_bits_stage1_entry_6_ppn» := BitVec.ofNat _ (word >>> 1263)
  «io_req_bits_stage1_entry_6_ppn_low» := BitVec.ofNat _ (word >>> 1304)
  «io_req_bits_stage1_entry_6_tag» := BitVec.ofNat _ (word >>> 1307)
  «io_req_bits_stage1_entry_6_v» := BitVec.ofNat _ (word >>> 1342)
  «io_req_bits_stage1_entry_6_vmid» := BitVec.ofNat _ (word >>> 1343)
  «io_req_bits_stage1_entry_7_asid» := BitVec.ofNat _ (word >>> 1357)
  «io_req_bits_stage1_entry_7_cf» := BitVec.ofNat _ (word >>> 1373)
  «io_req_bits_stage1_entry_7_level» := BitVec.ofNat _ (word >>> 1374)
  «io_req_bits_stage1_entry_7_n» := BitVec.ofNat _ (word >>> 1376)
  «io_req_bits_stage1_entry_7_pbmt» := BitVec.ofNat _ (word >>> 1377)
  «io_req_bits_stage1_entry_7_perm_a» := BitVec.ofNat _ (word >>> 1379)
  «io_req_bits_stage1_entry_7_perm_d» := BitVec.ofNat _ (word >>> 1380)
  «io_req_bits_stage1_entry_7_perm_g» := BitVec.ofNat _ (word >>> 1381)
  «io_req_bits_stage1_entry_7_perm_r» := BitVec.ofNat _ (word >>> 1382)
  «io_req_bits_stage1_entry_7_perm_u» := BitVec.ofNat _ (word >>> 1383)
  «io_req_bits_stage1_entry_7_perm_w» := BitVec.ofNat _ (word >>> 1384)
  «io_req_bits_stage1_entry_7_perm_x» := BitVec.ofNat _ (word >>> 1385)
  «io_req_bits_stage1_entry_7_pf» := BitVec.ofNat _ (word >>> 1386)
  «io_req_bits_stage1_entry_7_ppn» := BitVec.ofNat _ (word >>> 1387)
  «io_req_bits_stage1_entry_7_ppn_low» := BitVec.ofNat _ (word >>> 1428)
  «io_req_bits_stage1_entry_7_tag» := BitVec.ofNat _ (word >>> 1431)
  «io_req_bits_stage1_entry_7_v» := BitVec.ofNat _ (word >>> 1466)
  «io_req_bits_stage1_entry_7_vmid» := BitVec.ofNat _ (word >>> 1467)
  «io_req_bits_stage1_not_super» := BitVec.ofNat _ (word >>> 1481)
  «io_req_bits_stage1_pteidx_0» := BitVec.ofNat _ (word >>> 1482)
  «io_req_bits_stage1_pteidx_1» := BitVec.ofNat _ (word >>> 1483)
  «io_req_bits_stage1_pteidx_2» := BitVec.ofNat _ (word >>> 1484)
  «io_req_bits_stage1_pteidx_3» := BitVec.ofNat _ (word >>> 1485)
  «io_req_bits_stage1_pteidx_4» := BitVec.ofNat _ (word >>> 1486)
  «io_req_bits_stage1_pteidx_5» := BitVec.ofNat _ (word >>> 1487)
  «io_req_bits_stage1_pteidx_6» := BitVec.ofNat _ (word >>> 1488)
  «io_req_bits_stage1_pteidx_7» := BitVec.ofNat _ (word >>> 1489)
  «io_req_valid» := BitVec.ofNat _ (word >>> 1490)
  «io_resp_ready» := BitVec.ofNat _ (word >>> 1491)
  «io_sfence_valid» := BitVec.ofNat _ (word >>> 1492)
  «reset» := BitVec.ofNat _ (word >>> 1493)
}
def inputJson (value : Model.Inputs) : Json := Json.mkObj [("io_bitmap_req_ready", bitsJson value.«io_bitmap_req_ready».toNat), ("io_bitmap_resp_bits_cf", bitsJson value.«io_bitmap_resp_bits_cf».toNat), ("io_bitmap_resp_valid", bitsJson value.«io_bitmap_resp_valid».toNat), ("io_csr_hPBMTE", bitsJson value.«io_csr_hPBMTE».toNat), ("io_csr_hgatp_changed", bitsJson value.«io_csr_hgatp_changed».toNat), ("io_csr_hgatp_mode", bitsJson value.«io_csr_hgatp_mode».toNat), ("io_csr_hgatp_vmid", bitsJson value.«io_csr_hgatp_vmid».toNat), ("io_csr_mPBMTE", bitsJson value.«io_csr_mPBMTE».toNat), ("io_csr_mbmc_BME", bitsJson value.«io_csr_mbmc_BME».toNat), ("io_csr_mbmc_CMODE", bitsJson value.«io_csr_mbmc_CMODE».toNat), ("io_csr_priv_virt_changed", bitsJson value.«io_csr_priv_virt_changed».toNat), ("io_csr_satp_asid", bitsJson value.«io_csr_satp_asid».toNat), ("io_csr_satp_changed", bitsJson value.«io_csr_satp_changed».toNat), ("io_csr_satp_mode", bitsJson value.«io_csr_satp_mode».toNat), ("io_csr_satp_ppn", bitsJson value.«io_csr_satp_ppn».toNat), ("io_csr_vsatp_asid", bitsJson value.«io_csr_vsatp_asid».toNat), ("io_csr_vsatp_changed", bitsJson value.«io_csr_vsatp_changed».toNat), ("io_csr_vsatp_mode", bitsJson value.«io_csr_vsatp_mode».toNat), ("io_csr_vsatp_ppn", bitsJson value.«io_csr_vsatp_ppn».toNat), ("io_hptw_req_ready", bitsJson value.«io_hptw_req_ready».toNat), ("io_hptw_resp_bits_h_resp_entry_level", bitsJson value.«io_hptw_resp_bits_h_resp_entry_level».toNat), ("io_hptw_resp_bits_h_resp_entry_n", bitsJson value.«io_hptw_resp_bits_h_resp_entry_n».toNat), ("io_hptw_resp_bits_h_resp_entry_pbmt", bitsJson value.«io_hptw_resp_bits_h_resp_entry_pbmt».toNat), ("io_hptw_resp_bits_h_resp_entry_perm_a", bitsJson value.«io_hptw_resp_bits_h_resp_entry_perm_a».toNat), ("io_hptw_resp_bits_h_resp_entry_perm_d", bitsJson value.«io_hptw_resp_bits_h_resp_entry_perm_d».toNat), ("io_hptw_resp_bits_h_resp_entry_perm_r", bitsJson value.«io_hptw_resp_bits_h_resp_entry_perm_r».toNat), ("io_hptw_resp_bits_h_resp_entry_perm_w", bitsJson value.«io_hptw_resp_bits_h_resp_entry_perm_w».toNat), ("io_hptw_resp_bits_h_resp_entry_perm_x", bitsJson value.«io_hptw_resp_bits_h_resp_entry_perm_x».toNat), ("io_hptw_resp_bits_h_resp_entry_ppn", bitsJson value.«io_hptw_resp_bits_h_resp_entry_ppn».toNat), ("io_hptw_resp_bits_h_resp_entry_tag", bitsJson value.«io_hptw_resp_bits_h_resp_entry_tag».toNat), ("io_hptw_resp_bits_h_resp_entry_vmid", bitsJson value.«io_hptw_resp_bits_h_resp_entry_vmid».toNat), ("io_hptw_resp_bits_h_resp_gaf", bitsJson value.«io_hptw_resp_bits_h_resp_gaf».toNat), ("io_hptw_resp_bits_h_resp_gpf", bitsJson value.«io_hptw_resp_bits_h_resp_gpf».toNat), ("io_hptw_resp_valid", bitsJson value.«io_hptw_resp_valid».toNat), ("io_llptw_ready", bitsJson value.«io_llptw_ready».toNat), ("io_mem_mask", bitsJson value.«io_mem_mask».toNat), ("io_mem_req_ready", bitsJson value.«io_mem_req_ready».toNat), ("io_mem_resp_bits", bitsJson value.«io_mem_resp_bits».toNat), ("io_mem_resp_valid", bitsJson value.«io_mem_resp_valid».toNat), ("io_pmp_resp_ld", bitsJson value.«io_pmp_resp_ld».toNat), ("io_pmp_resp_mmio", bitsJson value.«io_pmp_resp_mmio».toNat), ("io_req_bits_bitmapCheck_SPlevel", bitsJson value.«io_req_bits_bitmapCheck_SPlevel».toNat), ("io_req_bits_bitmapCheck_jmp_bitmap_check", bitsJson value.«io_req_bits_bitmapCheck_jmp_bitmap_check».toNat), ("io_req_bits_bitmapCheck_pte", bitsJson value.«io_req_bits_bitmapCheck_pte».toNat), ("io_req_bits_l2Hit", bitsJson value.«io_req_bits_l2Hit».toNat), ("io_req_bits_l3Hit", bitsJson value.«io_req_bits_l3Hit».toNat), ("io_req_bits_ppn", bitsJson value.«io_req_bits_ppn».toNat), ("io_req_bits_req_info_s2xlate", bitsJson value.«io_req_bits_req_info_s2xlate».toNat), ("io_req_bits_req_info_source", bitsJson value.«io_req_bits_req_info_source».toNat), ("io_req_bits_req_info_vpn", bitsJson value.«io_req_bits_req_info_vpn».toNat), ("io_req_bits_stage1Hit", bitsJson value.«io_req_bits_stage1Hit».toNat), ("io_req_bits_stage1_entry_0_asid", bitsJson value.«io_req_bits_stage1_entry_0_asid».toNat), ("io_req_bits_stage1_entry_0_cf", bitsJson value.«io_req_bits_stage1_entry_0_cf».toNat), ("io_req_bits_stage1_entry_0_level", bitsJson value.«io_req_bits_stage1_entry_0_level».toNat), ("io_req_bits_stage1_entry_0_n", bitsJson value.«io_req_bits_stage1_entry_0_n».toNat), ("io_req_bits_stage1_entry_0_pbmt", bitsJson value.«io_req_bits_stage1_entry_0_pbmt».toNat), ("io_req_bits_stage1_entry_0_perm_a", bitsJson value.«io_req_bits_stage1_entry_0_perm_a».toNat), ("io_req_bits_stage1_entry_0_perm_d", bitsJson value.«io_req_bits_stage1_entry_0_perm_d».toNat), ("io_req_bits_stage1_entry_0_perm_g", bitsJson value.«io_req_bits_stage1_entry_0_perm_g».toNat), ("io_req_bits_stage1_entry_0_perm_r", bitsJson value.«io_req_bits_stage1_entry_0_perm_r».toNat), ("io_req_bits_stage1_entry_0_perm_u", bitsJson value.«io_req_bits_stage1_entry_0_perm_u».toNat), ("io_req_bits_stage1_entry_0_perm_w", bitsJson value.«io_req_bits_stage1_entry_0_perm_w».toNat), ("io_req_bits_stage1_entry_0_perm_x", bitsJson value.«io_req_bits_stage1_entry_0_perm_x».toNat), ("io_req_bits_stage1_entry_0_pf", bitsJson value.«io_req_bits_stage1_entry_0_pf».toNat), ("io_req_bits_stage1_entry_0_ppn", bitsJson value.«io_req_bits_stage1_entry_0_ppn».toNat), ("io_req_bits_stage1_entry_0_ppn_low", bitsJson value.«io_req_bits_stage1_entry_0_ppn_low».toNat), ("io_req_bits_stage1_entry_0_tag", bitsJson value.«io_req_bits_stage1_entry_0_tag».toNat), ("io_req_bits_stage1_entry_0_v", bitsJson value.«io_req_bits_stage1_entry_0_v».toNat), ("io_req_bits_stage1_entry_0_vmid", bitsJson value.«io_req_bits_stage1_entry_0_vmid».toNat), ("io_req_bits_stage1_entry_1_asid", bitsJson value.«io_req_bits_stage1_entry_1_asid».toNat), ("io_req_bits_stage1_entry_1_cf", bitsJson value.«io_req_bits_stage1_entry_1_cf».toNat), ("io_req_bits_stage1_entry_1_level", bitsJson value.«io_req_bits_stage1_entry_1_level».toNat), ("io_req_bits_stage1_entry_1_n", bitsJson value.«io_req_bits_stage1_entry_1_n».toNat), ("io_req_bits_stage1_entry_1_pbmt", bitsJson value.«io_req_bits_stage1_entry_1_pbmt».toNat), ("io_req_bits_stage1_entry_1_perm_a", bitsJson value.«io_req_bits_stage1_entry_1_perm_a».toNat), ("io_req_bits_stage1_entry_1_perm_d", bitsJson value.«io_req_bits_stage1_entry_1_perm_d».toNat), ("io_req_bits_stage1_entry_1_perm_g", bitsJson value.«io_req_bits_stage1_entry_1_perm_g».toNat), ("io_req_bits_stage1_entry_1_perm_r", bitsJson value.«io_req_bits_stage1_entry_1_perm_r».toNat), ("io_req_bits_stage1_entry_1_perm_u", bitsJson value.«io_req_bits_stage1_entry_1_perm_u».toNat), ("io_req_bits_stage1_entry_1_perm_w", bitsJson value.«io_req_bits_stage1_entry_1_perm_w».toNat), ("io_req_bits_stage1_entry_1_perm_x", bitsJson value.«io_req_bits_stage1_entry_1_perm_x».toNat), ("io_req_bits_stage1_entry_1_pf", bitsJson value.«io_req_bits_stage1_entry_1_pf».toNat), ("io_req_bits_stage1_entry_1_ppn", bitsJson value.«io_req_bits_stage1_entry_1_ppn».toNat), ("io_req_bits_stage1_entry_1_ppn_low", bitsJson value.«io_req_bits_stage1_entry_1_ppn_low».toNat), ("io_req_bits_stage1_entry_1_tag", bitsJson value.«io_req_bits_stage1_entry_1_tag».toNat), ("io_req_bits_stage1_entry_1_v", bitsJson value.«io_req_bits_stage1_entry_1_v».toNat), ("io_req_bits_stage1_entry_1_vmid", bitsJson value.«io_req_bits_stage1_entry_1_vmid».toNat), ("io_req_bits_stage1_entry_2_asid", bitsJson value.«io_req_bits_stage1_entry_2_asid».toNat), ("io_req_bits_stage1_entry_2_cf", bitsJson value.«io_req_bits_stage1_entry_2_cf».toNat), ("io_req_bits_stage1_entry_2_level", bitsJson value.«io_req_bits_stage1_entry_2_level».toNat), ("io_req_bits_stage1_entry_2_n", bitsJson value.«io_req_bits_stage1_entry_2_n».toNat), ("io_req_bits_stage1_entry_2_pbmt", bitsJson value.«io_req_bits_stage1_entry_2_pbmt».toNat), ("io_req_bits_stage1_entry_2_perm_a", bitsJson value.«io_req_bits_stage1_entry_2_perm_a».toNat), ("io_req_bits_stage1_entry_2_perm_d", bitsJson value.«io_req_bits_stage1_entry_2_perm_d».toNat), ("io_req_bits_stage1_entry_2_perm_g", bitsJson value.«io_req_bits_stage1_entry_2_perm_g».toNat), ("io_req_bits_stage1_entry_2_perm_r", bitsJson value.«io_req_bits_stage1_entry_2_perm_r».toNat), ("io_req_bits_stage1_entry_2_perm_u", bitsJson value.«io_req_bits_stage1_entry_2_perm_u».toNat), ("io_req_bits_stage1_entry_2_perm_w", bitsJson value.«io_req_bits_stage1_entry_2_perm_w».toNat), ("io_req_bits_stage1_entry_2_perm_x", bitsJson value.«io_req_bits_stage1_entry_2_perm_x».toNat), ("io_req_bits_stage1_entry_2_pf", bitsJson value.«io_req_bits_stage1_entry_2_pf».toNat), ("io_req_bits_stage1_entry_2_ppn", bitsJson value.«io_req_bits_stage1_entry_2_ppn».toNat), ("io_req_bits_stage1_entry_2_ppn_low", bitsJson value.«io_req_bits_stage1_entry_2_ppn_low».toNat), ("io_req_bits_stage1_entry_2_tag", bitsJson value.«io_req_bits_stage1_entry_2_tag».toNat), ("io_req_bits_stage1_entry_2_v", bitsJson value.«io_req_bits_stage1_entry_2_v».toNat), ("io_req_bits_stage1_entry_2_vmid", bitsJson value.«io_req_bits_stage1_entry_2_vmid».toNat), ("io_req_bits_stage1_entry_3_asid", bitsJson value.«io_req_bits_stage1_entry_3_asid».toNat), ("io_req_bits_stage1_entry_3_cf", bitsJson value.«io_req_bits_stage1_entry_3_cf».toNat), ("io_req_bits_stage1_entry_3_level", bitsJson value.«io_req_bits_stage1_entry_3_level».toNat), ("io_req_bits_stage1_entry_3_n", bitsJson value.«io_req_bits_stage1_entry_3_n».toNat), ("io_req_bits_stage1_entry_3_pbmt", bitsJson value.«io_req_bits_stage1_entry_3_pbmt».toNat), ("io_req_bits_stage1_entry_3_perm_a", bitsJson value.«io_req_bits_stage1_entry_3_perm_a».toNat), ("io_req_bits_stage1_entry_3_perm_d", bitsJson value.«io_req_bits_stage1_entry_3_perm_d».toNat), ("io_req_bits_stage1_entry_3_perm_g", bitsJson value.«io_req_bits_stage1_entry_3_perm_g».toNat), ("io_req_bits_stage1_entry_3_perm_r", bitsJson value.«io_req_bits_stage1_entry_3_perm_r».toNat), ("io_req_bits_stage1_entry_3_perm_u", bitsJson value.«io_req_bits_stage1_entry_3_perm_u».toNat), ("io_req_bits_stage1_entry_3_perm_w", bitsJson value.«io_req_bits_stage1_entry_3_perm_w».toNat), ("io_req_bits_stage1_entry_3_perm_x", bitsJson value.«io_req_bits_stage1_entry_3_perm_x».toNat), ("io_req_bits_stage1_entry_3_pf", bitsJson value.«io_req_bits_stage1_entry_3_pf».toNat), ("io_req_bits_stage1_entry_3_ppn", bitsJson value.«io_req_bits_stage1_entry_3_ppn».toNat), ("io_req_bits_stage1_entry_3_ppn_low", bitsJson value.«io_req_bits_stage1_entry_3_ppn_low».toNat), ("io_req_bits_stage1_entry_3_tag", bitsJson value.«io_req_bits_stage1_entry_3_tag».toNat), ("io_req_bits_stage1_entry_3_v", bitsJson value.«io_req_bits_stage1_entry_3_v».toNat), ("io_req_bits_stage1_entry_3_vmid", bitsJson value.«io_req_bits_stage1_entry_3_vmid».toNat), ("io_req_bits_stage1_entry_4_asid", bitsJson value.«io_req_bits_stage1_entry_4_asid».toNat), ("io_req_bits_stage1_entry_4_cf", bitsJson value.«io_req_bits_stage1_entry_4_cf».toNat), ("io_req_bits_stage1_entry_4_level", bitsJson value.«io_req_bits_stage1_entry_4_level».toNat), ("io_req_bits_stage1_entry_4_n", bitsJson value.«io_req_bits_stage1_entry_4_n».toNat), ("io_req_bits_stage1_entry_4_pbmt", bitsJson value.«io_req_bits_stage1_entry_4_pbmt».toNat), ("io_req_bits_stage1_entry_4_perm_a", bitsJson value.«io_req_bits_stage1_entry_4_perm_a».toNat), ("io_req_bits_stage1_entry_4_perm_d", bitsJson value.«io_req_bits_stage1_entry_4_perm_d».toNat), ("io_req_bits_stage1_entry_4_perm_g", bitsJson value.«io_req_bits_stage1_entry_4_perm_g».toNat), ("io_req_bits_stage1_entry_4_perm_r", bitsJson value.«io_req_bits_stage1_entry_4_perm_r».toNat), ("io_req_bits_stage1_entry_4_perm_u", bitsJson value.«io_req_bits_stage1_entry_4_perm_u».toNat), ("io_req_bits_stage1_entry_4_perm_w", bitsJson value.«io_req_bits_stage1_entry_4_perm_w».toNat), ("io_req_bits_stage1_entry_4_perm_x", bitsJson value.«io_req_bits_stage1_entry_4_perm_x».toNat), ("io_req_bits_stage1_entry_4_pf", bitsJson value.«io_req_bits_stage1_entry_4_pf».toNat), ("io_req_bits_stage1_entry_4_ppn", bitsJson value.«io_req_bits_stage1_entry_4_ppn».toNat), ("io_req_bits_stage1_entry_4_ppn_low", bitsJson value.«io_req_bits_stage1_entry_4_ppn_low».toNat), ("io_req_bits_stage1_entry_4_tag", bitsJson value.«io_req_bits_stage1_entry_4_tag».toNat), ("io_req_bits_stage1_entry_4_v", bitsJson value.«io_req_bits_stage1_entry_4_v».toNat), ("io_req_bits_stage1_entry_4_vmid", bitsJson value.«io_req_bits_stage1_entry_4_vmid».toNat), ("io_req_bits_stage1_entry_5_asid", bitsJson value.«io_req_bits_stage1_entry_5_asid».toNat), ("io_req_bits_stage1_entry_5_cf", bitsJson value.«io_req_bits_stage1_entry_5_cf».toNat), ("io_req_bits_stage1_entry_5_level", bitsJson value.«io_req_bits_stage1_entry_5_level».toNat), ("io_req_bits_stage1_entry_5_n", bitsJson value.«io_req_bits_stage1_entry_5_n».toNat), ("io_req_bits_stage1_entry_5_pbmt", bitsJson value.«io_req_bits_stage1_entry_5_pbmt».toNat), ("io_req_bits_stage1_entry_5_perm_a", bitsJson value.«io_req_bits_stage1_entry_5_perm_a».toNat), ("io_req_bits_stage1_entry_5_perm_d", bitsJson value.«io_req_bits_stage1_entry_5_perm_d».toNat), ("io_req_bits_stage1_entry_5_perm_g", bitsJson value.«io_req_bits_stage1_entry_5_perm_g».toNat), ("io_req_bits_stage1_entry_5_perm_r", bitsJson value.«io_req_bits_stage1_entry_5_perm_r».toNat), ("io_req_bits_stage1_entry_5_perm_u", bitsJson value.«io_req_bits_stage1_entry_5_perm_u».toNat), ("io_req_bits_stage1_entry_5_perm_w", bitsJson value.«io_req_bits_stage1_entry_5_perm_w».toNat), ("io_req_bits_stage1_entry_5_perm_x", bitsJson value.«io_req_bits_stage1_entry_5_perm_x».toNat), ("io_req_bits_stage1_entry_5_pf", bitsJson value.«io_req_bits_stage1_entry_5_pf».toNat), ("io_req_bits_stage1_entry_5_ppn", bitsJson value.«io_req_bits_stage1_entry_5_ppn».toNat), ("io_req_bits_stage1_entry_5_ppn_low", bitsJson value.«io_req_bits_stage1_entry_5_ppn_low».toNat), ("io_req_bits_stage1_entry_5_tag", bitsJson value.«io_req_bits_stage1_entry_5_tag».toNat), ("io_req_bits_stage1_entry_5_v", bitsJson value.«io_req_bits_stage1_entry_5_v».toNat), ("io_req_bits_stage1_entry_5_vmid", bitsJson value.«io_req_bits_stage1_entry_5_vmid».toNat), ("io_req_bits_stage1_entry_6_asid", bitsJson value.«io_req_bits_stage1_entry_6_asid».toNat), ("io_req_bits_stage1_entry_6_cf", bitsJson value.«io_req_bits_stage1_entry_6_cf».toNat), ("io_req_bits_stage1_entry_6_level", bitsJson value.«io_req_bits_stage1_entry_6_level».toNat), ("io_req_bits_stage1_entry_6_n", bitsJson value.«io_req_bits_stage1_entry_6_n».toNat), ("io_req_bits_stage1_entry_6_pbmt", bitsJson value.«io_req_bits_stage1_entry_6_pbmt».toNat), ("io_req_bits_stage1_entry_6_perm_a", bitsJson value.«io_req_bits_stage1_entry_6_perm_a».toNat), ("io_req_bits_stage1_entry_6_perm_d", bitsJson value.«io_req_bits_stage1_entry_6_perm_d».toNat), ("io_req_bits_stage1_entry_6_perm_g", bitsJson value.«io_req_bits_stage1_entry_6_perm_g».toNat), ("io_req_bits_stage1_entry_6_perm_r", bitsJson value.«io_req_bits_stage1_entry_6_perm_r».toNat), ("io_req_bits_stage1_entry_6_perm_u", bitsJson value.«io_req_bits_stage1_entry_6_perm_u».toNat), ("io_req_bits_stage1_entry_6_perm_w", bitsJson value.«io_req_bits_stage1_entry_6_perm_w».toNat), ("io_req_bits_stage1_entry_6_perm_x", bitsJson value.«io_req_bits_stage1_entry_6_perm_x».toNat), ("io_req_bits_stage1_entry_6_pf", bitsJson value.«io_req_bits_stage1_entry_6_pf».toNat), ("io_req_bits_stage1_entry_6_ppn", bitsJson value.«io_req_bits_stage1_entry_6_ppn».toNat), ("io_req_bits_stage1_entry_6_ppn_low", bitsJson value.«io_req_bits_stage1_entry_6_ppn_low».toNat), ("io_req_bits_stage1_entry_6_tag", bitsJson value.«io_req_bits_stage1_entry_6_tag».toNat), ("io_req_bits_stage1_entry_6_v", bitsJson value.«io_req_bits_stage1_entry_6_v».toNat), ("io_req_bits_stage1_entry_6_vmid", bitsJson value.«io_req_bits_stage1_entry_6_vmid».toNat), ("io_req_bits_stage1_entry_7_asid", bitsJson value.«io_req_bits_stage1_entry_7_asid».toNat), ("io_req_bits_stage1_entry_7_cf", bitsJson value.«io_req_bits_stage1_entry_7_cf».toNat), ("io_req_bits_stage1_entry_7_level", bitsJson value.«io_req_bits_stage1_entry_7_level».toNat), ("io_req_bits_stage1_entry_7_n", bitsJson value.«io_req_bits_stage1_entry_7_n».toNat), ("io_req_bits_stage1_entry_7_pbmt", bitsJson value.«io_req_bits_stage1_entry_7_pbmt».toNat), ("io_req_bits_stage1_entry_7_perm_a", bitsJson value.«io_req_bits_stage1_entry_7_perm_a».toNat), ("io_req_bits_stage1_entry_7_perm_d", bitsJson value.«io_req_bits_stage1_entry_7_perm_d».toNat), ("io_req_bits_stage1_entry_7_perm_g", bitsJson value.«io_req_bits_stage1_entry_7_perm_g».toNat), ("io_req_bits_stage1_entry_7_perm_r", bitsJson value.«io_req_bits_stage1_entry_7_perm_r».toNat), ("io_req_bits_stage1_entry_7_perm_u", bitsJson value.«io_req_bits_stage1_entry_7_perm_u».toNat), ("io_req_bits_stage1_entry_7_perm_w", bitsJson value.«io_req_bits_stage1_entry_7_perm_w».toNat), ("io_req_bits_stage1_entry_7_perm_x", bitsJson value.«io_req_bits_stage1_entry_7_perm_x».toNat), ("io_req_bits_stage1_entry_7_pf", bitsJson value.«io_req_bits_stage1_entry_7_pf».toNat), ("io_req_bits_stage1_entry_7_ppn", bitsJson value.«io_req_bits_stage1_entry_7_ppn».toNat), ("io_req_bits_stage1_entry_7_ppn_low", bitsJson value.«io_req_bits_stage1_entry_7_ppn_low».toNat), ("io_req_bits_stage1_entry_7_tag", bitsJson value.«io_req_bits_stage1_entry_7_tag».toNat), ("io_req_bits_stage1_entry_7_v", bitsJson value.«io_req_bits_stage1_entry_7_v».toNat), ("io_req_bits_stage1_entry_7_vmid", bitsJson value.«io_req_bits_stage1_entry_7_vmid».toNat), ("io_req_bits_stage1_not_super", bitsJson value.«io_req_bits_stage1_not_super».toNat), ("io_req_bits_stage1_pteidx_0", bitsJson value.«io_req_bits_stage1_pteidx_0».toNat), ("io_req_bits_stage1_pteidx_1", bitsJson value.«io_req_bits_stage1_pteidx_1».toNat), ("io_req_bits_stage1_pteidx_2", bitsJson value.«io_req_bits_stage1_pteidx_2».toNat), ("io_req_bits_stage1_pteidx_3", bitsJson value.«io_req_bits_stage1_pteidx_3».toNat), ("io_req_bits_stage1_pteidx_4", bitsJson value.«io_req_bits_stage1_pteidx_4».toNat), ("io_req_bits_stage1_pteidx_5", bitsJson value.«io_req_bits_stage1_pteidx_5».toNat), ("io_req_bits_stage1_pteidx_6", bitsJson value.«io_req_bits_stage1_pteidx_6».toNat), ("io_req_bits_stage1_pteidx_7", bitsJson value.«io_req_bits_stage1_pteidx_7».toNat), ("io_req_valid", bitsJson value.«io_req_valid».toNat), ("io_resp_ready", bitsJson value.«io_resp_ready».toNat), ("io_sfence_valid", bitsJson value.«io_sfence_valid».toNat), ("reset", bitsJson value.«reset».toNat)]
def outputJson (value : Model.Outputs) : Json := Json.mkObj [("io_bitmap_req_bits_bmppn", bitsJson value.«io_bitmap_req_bits_bmppn».toNat), ("io_bitmap_req_bits_level", bitsJson value.«io_bitmap_req_bits_level».toNat), ("io_bitmap_req_bits_n", bitsJson value.«io_bitmap_req_bits_n».toNat), ("io_bitmap_req_bits_s2xlate", bitsJson value.«io_bitmap_req_bits_s2xlate».toNat), ("io_bitmap_req_bits_vpn", bitsJson value.«io_bitmap_req_bits_vpn».toNat), ("io_bitmap_req_valid", bitsJson value.«io_bitmap_req_valid».toNat), ("io_bitmap_resp_ready", bitsJson value.«io_bitmap_resp_ready».toNat), ("io_hptw_req_bits_gvpn", bitsJson value.«io_hptw_req_bits_gvpn».toNat), ("io_hptw_req_bits_source", bitsJson value.«io_hptw_req_bits_source».toNat), ("io_hptw_req_valid", bitsJson value.«io_hptw_req_valid».toNat), ("io_llptw_bits_req_info_s2xlate", bitsJson value.«io_llptw_bits_req_info_s2xlate».toNat), ("io_llptw_bits_req_info_source", bitsJson value.«io_llptw_bits_req_info_source».toNat), ("io_llptw_bits_req_info_vpn", bitsJson value.«io_llptw_bits_req_info_vpn».toNat), ("io_llptw_valid", bitsJson value.«io_llptw_valid».toNat), ("io_mem_req_bits_addr", bitsJson value.«io_mem_req_bits_addr».toNat), ("io_mem_req_valid", bitsJson value.«io_mem_req_valid».toNat), ("io_perf_0_value", bitsJson value.«io_perf_0_value».toNat), ("io_perf_1_value", bitsJson value.«io_perf_1_value».toNat), ("io_perf_2_value", bitsJson value.«io_perf_2_value».toNat), ("io_perf_3_value", bitsJson value.«io_perf_3_value».toNat), ("io_perf_4_value", bitsJson value.«io_perf_4_value».toNat), ("io_perf_5_value", bitsJson value.«io_perf_5_value».toNat), ("io_perf_6_value", bitsJson value.«io_perf_6_value».toNat), ("io_pmp_req_bits_addr", bitsJson value.«io_pmp_req_bits_addr».toNat), ("io_refill_level", bitsJson value.«io_refill_level».toNat), ("io_refill_req_info_s2xlate", bitsJson value.«io_refill_req_info_s2xlate».toNat), ("io_refill_req_info_source", bitsJson value.«io_refill_req_info_source».toNat), ("io_refill_req_info_vpn", bitsJson value.«io_refill_req_info_vpn».toNat), ("io_req_ready", bitsJson value.«io_req_ready».toNat), ("io_resp_bits_h_resp_entry_level", bitsJson value.«io_resp_bits_h_resp_entry_level».toNat), ("io_resp_bits_h_resp_entry_n", bitsJson value.«io_resp_bits_h_resp_entry_n».toNat), ("io_resp_bits_h_resp_entry_pbmt", bitsJson value.«io_resp_bits_h_resp_entry_pbmt».toNat), ("io_resp_bits_h_resp_entry_perm_a", bitsJson value.«io_resp_bits_h_resp_entry_perm_a».toNat), ("io_resp_bits_h_resp_entry_perm_d", bitsJson value.«io_resp_bits_h_resp_entry_perm_d».toNat), ("io_resp_bits_h_resp_entry_perm_r", bitsJson value.«io_resp_bits_h_resp_entry_perm_r».toNat), ("io_resp_bits_h_resp_entry_perm_w", bitsJson value.«io_resp_bits_h_resp_entry_perm_w».toNat), ("io_resp_bits_h_resp_entry_perm_x", bitsJson value.«io_resp_bits_h_resp_entry_perm_x».toNat), ("io_resp_bits_h_resp_entry_ppn", bitsJson value.«io_resp_bits_h_resp_entry_ppn».toNat), ("io_resp_bits_h_resp_entry_tag", bitsJson value.«io_resp_bits_h_resp_entry_tag».toNat), ("io_resp_bits_h_resp_entry_vmid", bitsJson value.«io_resp_bits_h_resp_entry_vmid».toNat), ("io_resp_bits_h_resp_gaf", bitsJson value.«io_resp_bits_h_resp_gaf».toNat), ("io_resp_bits_h_resp_gpf", bitsJson value.«io_resp_bits_h_resp_gpf».toNat), ("io_resp_bits_resp_entry_0_af", bitsJson value.«io_resp_bits_resp_entry_0_af».toNat), ("io_resp_bits_resp_entry_0_asid", bitsJson value.«io_resp_bits_resp_entry_0_asid».toNat), ("io_resp_bits_resp_entry_0_cf", bitsJson value.«io_resp_bits_resp_entry_0_cf».toNat), ("io_resp_bits_resp_entry_0_level", bitsJson value.«io_resp_bits_resp_entry_0_level».toNat), ("io_resp_bits_resp_entry_0_n", bitsJson value.«io_resp_bits_resp_entry_0_n».toNat), ("io_resp_bits_resp_entry_0_pbmt", bitsJson value.«io_resp_bits_resp_entry_0_pbmt».toNat), ("io_resp_bits_resp_entry_0_perm_a", bitsJson value.«io_resp_bits_resp_entry_0_perm_a».toNat), ("io_resp_bits_resp_entry_0_perm_d", bitsJson value.«io_resp_bits_resp_entry_0_perm_d».toNat), ("io_resp_bits_resp_entry_0_perm_g", bitsJson value.«io_resp_bits_resp_entry_0_perm_g».toNat), ("io_resp_bits_resp_entry_0_perm_r", bitsJson value.«io_resp_bits_resp_entry_0_perm_r».toNat), ("io_resp_bits_resp_entry_0_perm_u", bitsJson value.«io_resp_bits_resp_entry_0_perm_u».toNat), ("io_resp_bits_resp_entry_0_perm_w", bitsJson value.«io_resp_bits_resp_entry_0_perm_w».toNat), ("io_resp_bits_resp_entry_0_perm_x", bitsJson value.«io_resp_bits_resp_entry_0_perm_x».toNat), ("io_resp_bits_resp_entry_0_pf", bitsJson value.«io_resp_bits_resp_entry_0_pf».toNat), ("io_resp_bits_resp_entry_0_ppn", bitsJson value.«io_resp_bits_resp_entry_0_ppn».toNat), ("io_resp_bits_resp_entry_0_ppn_low", bitsJson value.«io_resp_bits_resp_entry_0_ppn_low».toNat), ("io_resp_bits_resp_entry_0_tag", bitsJson value.«io_resp_bits_resp_entry_0_tag».toNat), ("io_resp_bits_resp_entry_0_v", bitsJson value.«io_resp_bits_resp_entry_0_v».toNat), ("io_resp_bits_resp_entry_0_vmid", bitsJson value.«io_resp_bits_resp_entry_0_vmid».toNat), ("io_resp_bits_resp_entry_1_af", bitsJson value.«io_resp_bits_resp_entry_1_af».toNat), ("io_resp_bits_resp_entry_1_asid", bitsJson value.«io_resp_bits_resp_entry_1_asid».toNat), ("io_resp_bits_resp_entry_1_cf", bitsJson value.«io_resp_bits_resp_entry_1_cf».toNat), ("io_resp_bits_resp_entry_1_level", bitsJson value.«io_resp_bits_resp_entry_1_level».toNat), ("io_resp_bits_resp_entry_1_n", bitsJson value.«io_resp_bits_resp_entry_1_n».toNat), ("io_resp_bits_resp_entry_1_pbmt", bitsJson value.«io_resp_bits_resp_entry_1_pbmt».toNat), ("io_resp_bits_resp_entry_1_perm_a", bitsJson value.«io_resp_bits_resp_entry_1_perm_a».toNat), ("io_resp_bits_resp_entry_1_perm_d", bitsJson value.«io_resp_bits_resp_entry_1_perm_d».toNat), ("io_resp_bits_resp_entry_1_perm_g", bitsJson value.«io_resp_bits_resp_entry_1_perm_g».toNat), ("io_resp_bits_resp_entry_1_perm_r", bitsJson value.«io_resp_bits_resp_entry_1_perm_r».toNat), ("io_resp_bits_resp_entry_1_perm_u", bitsJson value.«io_resp_bits_resp_entry_1_perm_u».toNat), ("io_resp_bits_resp_entry_1_perm_w", bitsJson value.«io_resp_bits_resp_entry_1_perm_w».toNat), ("io_resp_bits_resp_entry_1_perm_x", bitsJson value.«io_resp_bits_resp_entry_1_perm_x».toNat), ("io_resp_bits_resp_entry_1_pf", bitsJson value.«io_resp_bits_resp_entry_1_pf».toNat), ("io_resp_bits_resp_entry_1_ppn", bitsJson value.«io_resp_bits_resp_entry_1_ppn».toNat), ("io_resp_bits_resp_entry_1_ppn_low", bitsJson value.«io_resp_bits_resp_entry_1_ppn_low».toNat), ("io_resp_bits_resp_entry_1_tag", bitsJson value.«io_resp_bits_resp_entry_1_tag».toNat), ("io_resp_bits_resp_entry_1_v", bitsJson value.«io_resp_bits_resp_entry_1_v».toNat), ("io_resp_bits_resp_entry_1_vmid", bitsJson value.«io_resp_bits_resp_entry_1_vmid».toNat), ("io_resp_bits_resp_entry_2_af", bitsJson value.«io_resp_bits_resp_entry_2_af».toNat), ("io_resp_bits_resp_entry_2_asid", bitsJson value.«io_resp_bits_resp_entry_2_asid».toNat), ("io_resp_bits_resp_entry_2_cf", bitsJson value.«io_resp_bits_resp_entry_2_cf».toNat), ("io_resp_bits_resp_entry_2_level", bitsJson value.«io_resp_bits_resp_entry_2_level».toNat), ("io_resp_bits_resp_entry_2_n", bitsJson value.«io_resp_bits_resp_entry_2_n».toNat), ("io_resp_bits_resp_entry_2_pbmt", bitsJson value.«io_resp_bits_resp_entry_2_pbmt».toNat), ("io_resp_bits_resp_entry_2_perm_a", bitsJson value.«io_resp_bits_resp_entry_2_perm_a».toNat), ("io_resp_bits_resp_entry_2_perm_d", bitsJson value.«io_resp_bits_resp_entry_2_perm_d».toNat), ("io_resp_bits_resp_entry_2_perm_g", bitsJson value.«io_resp_bits_resp_entry_2_perm_g».toNat), ("io_resp_bits_resp_entry_2_perm_r", bitsJson value.«io_resp_bits_resp_entry_2_perm_r».toNat), ("io_resp_bits_resp_entry_2_perm_u", bitsJson value.«io_resp_bits_resp_entry_2_perm_u».toNat), ("io_resp_bits_resp_entry_2_perm_w", bitsJson value.«io_resp_bits_resp_entry_2_perm_w».toNat), ("io_resp_bits_resp_entry_2_perm_x", bitsJson value.«io_resp_bits_resp_entry_2_perm_x».toNat), ("io_resp_bits_resp_entry_2_pf", bitsJson value.«io_resp_bits_resp_entry_2_pf».toNat), ("io_resp_bits_resp_entry_2_ppn", bitsJson value.«io_resp_bits_resp_entry_2_ppn».toNat), ("io_resp_bits_resp_entry_2_ppn_low", bitsJson value.«io_resp_bits_resp_entry_2_ppn_low».toNat), ("io_resp_bits_resp_entry_2_tag", bitsJson value.«io_resp_bits_resp_entry_2_tag».toNat), ("io_resp_bits_resp_entry_2_v", bitsJson value.«io_resp_bits_resp_entry_2_v».toNat), ("io_resp_bits_resp_entry_2_vmid", bitsJson value.«io_resp_bits_resp_entry_2_vmid».toNat), ("io_resp_bits_resp_entry_3_af", bitsJson value.«io_resp_bits_resp_entry_3_af».toNat), ("io_resp_bits_resp_entry_3_asid", bitsJson value.«io_resp_bits_resp_entry_3_asid».toNat), ("io_resp_bits_resp_entry_3_cf", bitsJson value.«io_resp_bits_resp_entry_3_cf».toNat), ("io_resp_bits_resp_entry_3_level", bitsJson value.«io_resp_bits_resp_entry_3_level».toNat), ("io_resp_bits_resp_entry_3_n", bitsJson value.«io_resp_bits_resp_entry_3_n».toNat), ("io_resp_bits_resp_entry_3_pbmt", bitsJson value.«io_resp_bits_resp_entry_3_pbmt».toNat), ("io_resp_bits_resp_entry_3_perm_a", bitsJson value.«io_resp_bits_resp_entry_3_perm_a».toNat), ("io_resp_bits_resp_entry_3_perm_d", bitsJson value.«io_resp_bits_resp_entry_3_perm_d».toNat), ("io_resp_bits_resp_entry_3_perm_g", bitsJson value.«io_resp_bits_resp_entry_3_perm_g».toNat), ("io_resp_bits_resp_entry_3_perm_r", bitsJson value.«io_resp_bits_resp_entry_3_perm_r».toNat), ("io_resp_bits_resp_entry_3_perm_u", bitsJson value.«io_resp_bits_resp_entry_3_perm_u».toNat), ("io_resp_bits_resp_entry_3_perm_w", bitsJson value.«io_resp_bits_resp_entry_3_perm_w».toNat), ("io_resp_bits_resp_entry_3_perm_x", bitsJson value.«io_resp_bits_resp_entry_3_perm_x».toNat), ("io_resp_bits_resp_entry_3_pf", bitsJson value.«io_resp_bits_resp_entry_3_pf».toNat), ("io_resp_bits_resp_entry_3_ppn", bitsJson value.«io_resp_bits_resp_entry_3_ppn».toNat), ("io_resp_bits_resp_entry_3_ppn_low", bitsJson value.«io_resp_bits_resp_entry_3_ppn_low».toNat), ("io_resp_bits_resp_entry_3_tag", bitsJson value.«io_resp_bits_resp_entry_3_tag».toNat), ("io_resp_bits_resp_entry_3_v", bitsJson value.«io_resp_bits_resp_entry_3_v».toNat), ("io_resp_bits_resp_entry_3_vmid", bitsJson value.«io_resp_bits_resp_entry_3_vmid».toNat), ("io_resp_bits_resp_entry_4_af", bitsJson value.«io_resp_bits_resp_entry_4_af».toNat), ("io_resp_bits_resp_entry_4_asid", bitsJson value.«io_resp_bits_resp_entry_4_asid».toNat), ("io_resp_bits_resp_entry_4_cf", bitsJson value.«io_resp_bits_resp_entry_4_cf».toNat), ("io_resp_bits_resp_entry_4_level", bitsJson value.«io_resp_bits_resp_entry_4_level».toNat), ("io_resp_bits_resp_entry_4_n", bitsJson value.«io_resp_bits_resp_entry_4_n».toNat), ("io_resp_bits_resp_entry_4_pbmt", bitsJson value.«io_resp_bits_resp_entry_4_pbmt».toNat), ("io_resp_bits_resp_entry_4_perm_a", bitsJson value.«io_resp_bits_resp_entry_4_perm_a».toNat), ("io_resp_bits_resp_entry_4_perm_d", bitsJson value.«io_resp_bits_resp_entry_4_perm_d».toNat), ("io_resp_bits_resp_entry_4_perm_g", bitsJson value.«io_resp_bits_resp_entry_4_perm_g».toNat), ("io_resp_bits_resp_entry_4_perm_r", bitsJson value.«io_resp_bits_resp_entry_4_perm_r».toNat), ("io_resp_bits_resp_entry_4_perm_u", bitsJson value.«io_resp_bits_resp_entry_4_perm_u».toNat), ("io_resp_bits_resp_entry_4_perm_w", bitsJson value.«io_resp_bits_resp_entry_4_perm_w».toNat), ("io_resp_bits_resp_entry_4_perm_x", bitsJson value.«io_resp_bits_resp_entry_4_perm_x».toNat), ("io_resp_bits_resp_entry_4_pf", bitsJson value.«io_resp_bits_resp_entry_4_pf».toNat), ("io_resp_bits_resp_entry_4_ppn", bitsJson value.«io_resp_bits_resp_entry_4_ppn».toNat), ("io_resp_bits_resp_entry_4_ppn_low", bitsJson value.«io_resp_bits_resp_entry_4_ppn_low».toNat), ("io_resp_bits_resp_entry_4_tag", bitsJson value.«io_resp_bits_resp_entry_4_tag».toNat), ("io_resp_bits_resp_entry_4_v", bitsJson value.«io_resp_bits_resp_entry_4_v».toNat), ("io_resp_bits_resp_entry_4_vmid", bitsJson value.«io_resp_bits_resp_entry_4_vmid».toNat), ("io_resp_bits_resp_entry_5_af", bitsJson value.«io_resp_bits_resp_entry_5_af».toNat), ("io_resp_bits_resp_entry_5_asid", bitsJson value.«io_resp_bits_resp_entry_5_asid».toNat), ("io_resp_bits_resp_entry_5_cf", bitsJson value.«io_resp_bits_resp_entry_5_cf».toNat), ("io_resp_bits_resp_entry_5_level", bitsJson value.«io_resp_bits_resp_entry_5_level».toNat), ("io_resp_bits_resp_entry_5_n", bitsJson value.«io_resp_bits_resp_entry_5_n».toNat), ("io_resp_bits_resp_entry_5_pbmt", bitsJson value.«io_resp_bits_resp_entry_5_pbmt».toNat), ("io_resp_bits_resp_entry_5_perm_a", bitsJson value.«io_resp_bits_resp_entry_5_perm_a».toNat), ("io_resp_bits_resp_entry_5_perm_d", bitsJson value.«io_resp_bits_resp_entry_5_perm_d».toNat), ("io_resp_bits_resp_entry_5_perm_g", bitsJson value.«io_resp_bits_resp_entry_5_perm_g».toNat), ("io_resp_bits_resp_entry_5_perm_r", bitsJson value.«io_resp_bits_resp_entry_5_perm_r».toNat), ("io_resp_bits_resp_entry_5_perm_u", bitsJson value.«io_resp_bits_resp_entry_5_perm_u».toNat), ("io_resp_bits_resp_entry_5_perm_w", bitsJson value.«io_resp_bits_resp_entry_5_perm_w».toNat), ("io_resp_bits_resp_entry_5_perm_x", bitsJson value.«io_resp_bits_resp_entry_5_perm_x».toNat), ("io_resp_bits_resp_entry_5_pf", bitsJson value.«io_resp_bits_resp_entry_5_pf».toNat), ("io_resp_bits_resp_entry_5_ppn", bitsJson value.«io_resp_bits_resp_entry_5_ppn».toNat), ("io_resp_bits_resp_entry_5_ppn_low", bitsJson value.«io_resp_bits_resp_entry_5_ppn_low».toNat), ("io_resp_bits_resp_entry_5_tag", bitsJson value.«io_resp_bits_resp_entry_5_tag».toNat), ("io_resp_bits_resp_entry_5_v", bitsJson value.«io_resp_bits_resp_entry_5_v».toNat), ("io_resp_bits_resp_entry_5_vmid", bitsJson value.«io_resp_bits_resp_entry_5_vmid».toNat), ("io_resp_bits_resp_entry_6_af", bitsJson value.«io_resp_bits_resp_entry_6_af».toNat), ("io_resp_bits_resp_entry_6_asid", bitsJson value.«io_resp_bits_resp_entry_6_asid».toNat), ("io_resp_bits_resp_entry_6_cf", bitsJson value.«io_resp_bits_resp_entry_6_cf».toNat), ("io_resp_bits_resp_entry_6_level", bitsJson value.«io_resp_bits_resp_entry_6_level».toNat), ("io_resp_bits_resp_entry_6_n", bitsJson value.«io_resp_bits_resp_entry_6_n».toNat), ("io_resp_bits_resp_entry_6_pbmt", bitsJson value.«io_resp_bits_resp_entry_6_pbmt».toNat), ("io_resp_bits_resp_entry_6_perm_a", bitsJson value.«io_resp_bits_resp_entry_6_perm_a».toNat), ("io_resp_bits_resp_entry_6_perm_d", bitsJson value.«io_resp_bits_resp_entry_6_perm_d».toNat), ("io_resp_bits_resp_entry_6_perm_g", bitsJson value.«io_resp_bits_resp_entry_6_perm_g».toNat), ("io_resp_bits_resp_entry_6_perm_r", bitsJson value.«io_resp_bits_resp_entry_6_perm_r».toNat), ("io_resp_bits_resp_entry_6_perm_u", bitsJson value.«io_resp_bits_resp_entry_6_perm_u».toNat), ("io_resp_bits_resp_entry_6_perm_w", bitsJson value.«io_resp_bits_resp_entry_6_perm_w».toNat), ("io_resp_bits_resp_entry_6_perm_x", bitsJson value.«io_resp_bits_resp_entry_6_perm_x».toNat), ("io_resp_bits_resp_entry_6_pf", bitsJson value.«io_resp_bits_resp_entry_6_pf».toNat), ("io_resp_bits_resp_entry_6_ppn", bitsJson value.«io_resp_bits_resp_entry_6_ppn».toNat), ("io_resp_bits_resp_entry_6_ppn_low", bitsJson value.«io_resp_bits_resp_entry_6_ppn_low».toNat), ("io_resp_bits_resp_entry_6_tag", bitsJson value.«io_resp_bits_resp_entry_6_tag».toNat), ("io_resp_bits_resp_entry_6_v", bitsJson value.«io_resp_bits_resp_entry_6_v».toNat), ("io_resp_bits_resp_entry_6_vmid", bitsJson value.«io_resp_bits_resp_entry_6_vmid».toNat), ("io_resp_bits_resp_entry_7_af", bitsJson value.«io_resp_bits_resp_entry_7_af».toNat), ("io_resp_bits_resp_entry_7_asid", bitsJson value.«io_resp_bits_resp_entry_7_asid».toNat), ("io_resp_bits_resp_entry_7_cf", bitsJson value.«io_resp_bits_resp_entry_7_cf».toNat), ("io_resp_bits_resp_entry_7_level", bitsJson value.«io_resp_bits_resp_entry_7_level».toNat), ("io_resp_bits_resp_entry_7_n", bitsJson value.«io_resp_bits_resp_entry_7_n».toNat), ("io_resp_bits_resp_entry_7_pbmt", bitsJson value.«io_resp_bits_resp_entry_7_pbmt».toNat), ("io_resp_bits_resp_entry_7_perm_a", bitsJson value.«io_resp_bits_resp_entry_7_perm_a».toNat), ("io_resp_bits_resp_entry_7_perm_d", bitsJson value.«io_resp_bits_resp_entry_7_perm_d».toNat), ("io_resp_bits_resp_entry_7_perm_g", bitsJson value.«io_resp_bits_resp_entry_7_perm_g».toNat), ("io_resp_bits_resp_entry_7_perm_r", bitsJson value.«io_resp_bits_resp_entry_7_perm_r».toNat), ("io_resp_bits_resp_entry_7_perm_u", bitsJson value.«io_resp_bits_resp_entry_7_perm_u».toNat), ("io_resp_bits_resp_entry_7_perm_w", bitsJson value.«io_resp_bits_resp_entry_7_perm_w».toNat), ("io_resp_bits_resp_entry_7_perm_x", bitsJson value.«io_resp_bits_resp_entry_7_perm_x».toNat), ("io_resp_bits_resp_entry_7_pf", bitsJson value.«io_resp_bits_resp_entry_7_pf».toNat), ("io_resp_bits_resp_entry_7_ppn", bitsJson value.«io_resp_bits_resp_entry_7_ppn».toNat), ("io_resp_bits_resp_entry_7_ppn_low", bitsJson value.«io_resp_bits_resp_entry_7_ppn_low».toNat), ("io_resp_bits_resp_entry_7_tag", bitsJson value.«io_resp_bits_resp_entry_7_tag».toNat), ("io_resp_bits_resp_entry_7_v", bitsJson value.«io_resp_bits_resp_entry_7_v».toNat), ("io_resp_bits_resp_entry_7_vmid", bitsJson value.«io_resp_bits_resp_entry_7_vmid».toNat), ("io_resp_bits_resp_not_super", bitsJson value.«io_resp_bits_resp_not_super».toNat), ("io_resp_bits_resp_pteidx_0", bitsJson value.«io_resp_bits_resp_pteidx_0».toNat), ("io_resp_bits_resp_pteidx_1", bitsJson value.«io_resp_bits_resp_pteidx_1».toNat), ("io_resp_bits_resp_pteidx_2", bitsJson value.«io_resp_bits_resp_pteidx_2».toNat), ("io_resp_bits_resp_pteidx_3", bitsJson value.«io_resp_bits_resp_pteidx_3».toNat), ("io_resp_bits_resp_pteidx_4", bitsJson value.«io_resp_bits_resp_pteidx_4».toNat), ("io_resp_bits_resp_pteidx_5", bitsJson value.«io_resp_bits_resp_pteidx_5».toNat), ("io_resp_bits_resp_pteidx_6", bitsJson value.«io_resp_bits_resp_pteidx_6».toNat), ("io_resp_bits_resp_pteidx_7", bitsJson value.«io_resp_bits_resp_pteidx_7».toNat), ("io_resp_bits_s2xlate", bitsJson value.«io_resp_bits_s2xlate».toNat), ("io_resp_bits_source", bitsJson value.«io_resp_bits_source».toNat), ("io_resp_valid", bitsJson value.«io_resp_valid».toNat)]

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
