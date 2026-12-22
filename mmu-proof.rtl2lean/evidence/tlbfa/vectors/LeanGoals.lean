import Verification

namespace Cases
open Model
def idle : Inputs := default
def rst : Inputs := { idle with reset := 1 }
def readAt (m : BitVec 2) : Inputs := { idle with io_r_req_0_valid := 1, io_r_req_0_bits_s2xlate := m }
def fill (w : Nat) (m : BitVec 2) : Inputs :=
  { idle with
    io_w_valid := 1, io_w_bits_wayIdx := BitVec.ofNat 6 w, io_w_bits_data_s2xlate := m
    io_w_bits_data_s1_entry_v := 1, io_w_bits_data_s1_valididx_0 := 1, io_w_bits_data_s1_pteidx_0 := 1
    io_w_bits_data_s1_entry_ppn := 1, io_w_bits_data_s1_ppn_low_0 := 1, io_w_bits_data_s2_entry_ppn := 17
    io_w_bits_data_s1_entry_pbmt := 1, io_w_bits_data_s2_entry_pbmt := 3
    io_w_bits_data_s1_entry_perm_r := 1, io_w_bits_data_s2_entry_perm_x := 1 }
def observe (xs : List Inputs) : List Outputs :=
  (runPrefix (initialState 0) xs).map Frame.outputs
def hit (o : Outputs) := o.io_r_resp_0_bits_hit == 1
def touch (o : Outputs) (w : Nat) := o.io_access_0_touch_ways_valid == 1 && o.io_access_0_touch_ways_bits.toNat == w
def translated (o : Outputs) (m : BitVec 2) :=
  hit o && o.io_r_resp_0_bits_ppn_0 == (if m.toNat < 2 then 9 else 17) &&
  o.io_r_resp_0_bits_s2xlate_0 == m && o.io_r_resp_0_bits_pbmt_0 == 1 && o.io_r_resp_0_bits_g_pbmt_0 == 3 &&
  o.io_r_resp_0_bits_perm_0_r == 1 && o.io_r_resp_0_bits_perm_0_v == 1 && o.io_r_resp_0_bits_g_perm_0_x == 1 &&
  [o.io_r_resp_0_bits_perm_0_a,o.io_r_resp_0_bits_perm_0_af,o.io_r_resp_0_bits_perm_0_d,
   o.io_r_resp_0_bits_perm_0_pf,o.io_r_resp_0_bits_perm_0_u,o.io_r_resp_0_bits_perm_0_w,o.io_r_resp_0_bits_perm_0_x,
   o.io_r_resp_0_bits_g_perm_0_a,o.io_r_resp_0_bits_g_perm_0_af,o.io_r_resp_0_bits_g_perm_0_d,
   o.io_r_resp_0_bits_g_perm_0_pf,o.io_r_resp_0_bits_g_perm_0_r,o.io_r_resp_0_bits_g_perm_0_w].all (· == 0)
def wayCase (w : Nat) :=
  let replace := { fill w 0 with io_r_req_0_valid := 1, io_w_bits_data_s1_ppn_low_0 := 2 }
  let os := observe [rst, fill w 0, readAt 0, replace, readAt 0, idle]
  if w < 48 then translated os[3]! 0 && touch os[3]! w && !hit os[4]! && touch os[4]! w &&
    hit os[5]! && touch os[5]! w && os[5]!.io_r_resp_0_bits_ppn_0 == 10
  else !hit os[3]! && !hit os[4]! && !hit os[5]!
def modes (n : Nat) :=
  let m := BitVec.ofNat 2 n
  let os := observe [rst, fill 6 m, readAt m, readAt (m+1), idle]
  translated os[3]! m && !hit os[4]!
def invalidate (n : Nat) (collision : Bool) :=
  let m : BitVec 2 := if n == 0 then 0 else 2
  let f := { (if collision then fill 7 m else idle) with
    io_sfence_valid := 1,
    io_sfence_bits_rs1 := 1, io_sfence_bits_rs2 := 1, io_sfence_bits_hv := if n == 1 then 1 else 0,
    io_sfence_bits_hg := if n == 2 then 1 else 0 }
  let os := observe [rst, fill 7 m, readAt m, f, readAt m, idle]
  translated os[3]! m && !hit os[5]!
end Cases

namespace RTL2LeanGoals
/-- [FG-CORE/FC-BEHAVIOR/CK-EVENT-RESULT] CASE-NORMAL: four representative leaf translations and mismatched category misses from a zero seed. -/
def goal_modes : Prop := (List.range 4).all Cases.modes = true
/-- [FG-CORE/FC-BEHAVIOR/CK-REFILL-VISIBLE] CASE-BOUNDARY: sweep 64 selectors with fixed leaf, replacement, simultaneous read and readback from a zero seed. -/
def goal_selectors : Prop := (List.range 64).all Cases.wayCase = true
/-- [FG-RECOVERY/FC-RECOVERY/CK-RECOVERY] CASE-RECOVERY: three whole-space fences with and without a colliding fill from a zero seed. -/
def goal_fences : Prop := (List.range 3).all (fun n => Cases.invalidate n false && Cases.invalidate n true) = true
end RTL2LeanGoals
