import Verification
namespace Cases
open Model
def z : Inputs := { (default : Inputs) with io_csr_hgatp_mode := 8, io_csr_hgatp_ppn := 16, io_l0_way_info := 6 }
def rst := { z with reset := 1 }
def req := { z with io_req_valid := 1, io_req_bits_gvpn := 263171, io_req_bits_source := 2, io_req_bits_id := 5 }
def mem := { z with io_mem_req_ready := 1 }
def ret (pte : BitVec 64) := { z with io_mem_resp_valid := 1, io_mem_resp_bits := pte }
def hold (pte : BitVec 64) := { z with io_mem_resp_bits := pte }
def run (xs : List Inputs) (seed : BitVec 171 := 0) := (runPrefix (initialState seed) xs).map Frame.outputs
def quiet (o : Outputs) := o.io_req_ready == 1 && o.io_resp_valid == 0 && o.io_bitmap_req_valid == 0 && o.io_mem_req_valid == 0
def fault (o : Outputs) := o.io_resp_valid == 1 && o.io_resp_bits_resp_gaf == 1 && o.io_resp_bits_resp_gpf == 0 &&
  o.io_resp_bits_resp_entry_ppn == 0 && o.io_resp_bits_resp_entry_n == 0 && o.io_resp_bits_resp_entry_pbmt == 0 &&
  o.io_resp_bits_resp_entry_perm_d == 0 && o.io_resp_bits_resp_entry_perm_a == 0 && o.io_resp_bits_resp_entry_perm_x == 0 &&
  o.io_resp_bits_resp_entry_perm_w == 0 && o.io_resp_bits_resp_entry_perm_r == 0
def leaf : BitVec 64 := 0x1453
def path3 := [rst,req,z,mem,ret 0x801,hold 0x801,{mem with io_mem_resp_bits := 0x801},ret 0xc01,hold 0xc01,{mem with io_mem_resp_bits := 0xc01},ret leaf,hold leaf]
def accept :=
  let a := run path3
  a[1]!.io_req_ready == 1 && a[2]!.io_req_ready == 0 && a[2]!.io_refill_req_info_source == 2 &&
  a[11]!.io_resp_valid == 1 && a[11]!.io_resp_bits_id == 5 && a[11]!.io_resp_bits_resp_entry_tag == 263171 && a[11]!.io_resp_bits_resp_entry_level == 0
def walk :=
  let a := run path3
  let bad := run [rst,req,z,mem,ret leaf,hold leaf]
  let hit := run [rst,{req with io_req_bits_l1Hit := 1, io_req_bits_ppn := 7},z,mem]
  let wide := run ([rst,req,z,mem].map fun i => { i with io_csr_hgatp_mode := 9, io_req_bits_gvpn := 134217728 })
  a[3]!.io_mem_req_valid == 1 && a[3]!.io_mem_req_bits_addr == 0x10008 && a[3]!.io_refill_level == 2 &&
  a[6]!.io_mem_req_valid == 1 && a[6]!.io_mem_req_bits_addr == 0x2010 && a[6]!.io_refill_level == 1 &&
  a[9]!.io_mem_req_valid == 1 && a[9]!.io_mem_req_bits_addr == 0x3018 && a[9]!.io_refill_level == 0 &&
  a[11]!.io_resp_valid == 1 && a[11]!.io_resp_bits_resp_gpf == 0 && a[11]!.io_resp_bits_resp_entry_ppn == 5 &&
  bad[5]!.io_resp_valid == 1 && bad[5]!.io_resp_bits_resp_gpf == 1 && hit[3]!.io_mem_req_bits_addr == 0x7018 &&
  wide[3]!.io_mem_req_bits_addr == 0x10008 && wide[3]!.io_refill_level == 3
def waitPath := [rst,req,z,z,z,{ z with io_mem_mask := 1 },mem,ret 0x53,hold 0x53,{ (hold 0x53) with io_resp_ready := 1 },z]
def memCheck :=
  let a := run waitPath
  a[3]!.io_mem_req_valid == 1 && a[4]!.io_mem_req_valid == 1 && a[3]!.io_mem_req_bits_addr == a[4]!.io_mem_req_bits_addr &&
  a[5]!.io_mem_req_valid == 0 && a[6]!.io_mem_req_valid == 1 && a[6]!.io_mem_req_bits_addr == 0x10008 && quiet a[10]!
def deny (i : Inputs) := [rst,req,i,z,z,{z with io_resp_ready := 1},z]
def denied := [{z with io_pmp_resp_ld := 1},{z with io_pmp_resp_mmio := 1}].all fun i =>
  let a := run (deny i)
  a.all (fun o => o.io_mem_req_valid == 0) && fault a[4]! && fault a[5]! && quiet a[6]!
def bm (cf : BitVec 1) := [rst,{ req with io_req_bits_l1Hit := 1 },z,mem,ret leaf,hold leaf,hold leaf,
  { (hold leaf) with io_bitmap_req_ready := 1 },{ (hold leaf) with io_bitmap_resp_valid := 1, io_bitmap_resp_bits_cf := cf },
  { (hold leaf) with io_resp_ready := 1 },z].map fun i => { i with io_csr_mbmc_BME := 1 }
def bitmap := [0#1,1#1].all fun cf =>
  let a := run (bm cf)
  let b := a[6]!
  b.io_bitmap_req_valid == 1 && b.io_bitmap_req_bits_bmppn == 5 && b.io_bitmap_req_bits_vpn == 263171 && b.io_bitmap_req_bits_level == 0 &&
  b.io_bitmap_req_bits_way_info == 6 && b.io_bitmap_req_bits_n == 0 && a[7]!.io_bitmap_req_valid == 1 && a[8]!.io_bitmap_resp_ready == 1 &&
  (if cf == 1 then fault a[9]! else a[9]!.io_resp_valid == 1 && a[9]!.io_resp_bits_resp_gaf == 0 && a[9]!.io_resp_bits_resp_entry_ppn == 5) && quiet a[10]!
def cached (k : Nat) (sp : BitVec 1) := { req with
  io_req_bits_bitmapCheck_jmp_bitmap_check := 1,
  io_req_bits_bitmapCheck_fromSP := sp, io_req_bits_bitmapCheck_SPlevel := 1, io_req_bits_bitmapCheck_hitway := 9,
  io_req_bits_gvpn := BitVec.ofNat 38 k, io_req_bits_bitmapCheck_pte := 0x80053,
  io_req_bits_bitmapCheck_ptes_0 := 0x53, io_req_bits_bitmapCheck_ptes_1 := 0x453, io_req_bits_bitmapCheck_ptes_2 := 0x853,
  io_req_bits_bitmapCheck_ptes_3 := 0xc53, io_req_bits_bitmapCheck_ptes_4 := 0x1053, io_req_bits_bitmapCheck_ptes_5 := 0x1453,
  io_req_bits_bitmapCheck_ptes_6 := 0x1853, io_req_bits_bitmapCheck_ptes_7 := 0x1c53 }
def jumpPath (i : Inputs) := [rst,i,{z with io_bitmap_req_ready := 1},{z with io_bitmap_resp_valid := 1},{z with io_resp_ready := 1},z]
def jump := (List.range 8).all fun k => [0#1,1#1].all fun sp =>
  let a := run (jumpPath (cached k sp))
  let ppn := if sp == 1 then 512 else k
  a.all (fun o => o.io_mem_req_valid == 0) && a[2]!.io_bitmap_req_valid == 1 && a[2]!.io_bitmap_req_bits_way_info == 9 &&
  a[2]!.io_bitmap_req_bits_bmppn.toNat == ppn && a[3]!.io_bitmap_resp_ready == 1 && a[4]!.io_resp_valid == 1 &&
  a[4]!.io_resp_bits_resp_entry_level.toNat == sp.toNat && a[4]!.io_resp_bits_resp_entry_ppn.toNat == ppn &&
  a[4]!.io_resp_bits_resp_entry_perm_r == 1 && a[4]!.io_resp_bits_resp_entry_perm_a == 1 && quiet a[5]!
def resp :=
  let a := run waitPath
  let p := 0x8000000000002053#64
  let n := run [rst,{req with io_req_bits_l1Hit := 1},z,mem,ret p,hold p]
  a[8]!.io_resp_valid == 1 && a[9]!.io_resp_valid == 1 && a[8]!.io_resp_bits_resp_entry_tag == a[9]!.io_resp_bits_resp_entry_tag &&
  a[8]!.io_resp_bits_resp_gpf == 0 && a[8]!.io_resp_bits_resp_gaf == 0 && quiet a[10]! &&
  n[5]!.io_resp_valid == 1 && n[5]!.io_resp_bits_resp_entry_n == 1 && n[5]!.io_resp_bits_resp_gpf == 0 && denied && bitmap
def cancel (xs : List Inputs) (n : Nat) (f : Inputs → Inputs) :=
  let a := run (xs.take n ++ [f xs[n]!,z,req,z,mem,ret 0x53,hold 0x53])
  quiet a[n+1]! && quiet a[n+2]! && a[n+3]!.io_req_ready == 0 && a[n+4]!.io_mem_req_valid == 1 && a[n+6]!.io_resp_valid == 1 && a[n+6]!.io_resp_bits_resp_gaf == 0
def flushes := [(fun i : Inputs => {i with io_sfence_valid := 1}),(fun i => {i with io_csr_satp_changed := 1}),
  (fun i => {i with io_csr_vsatp_changed := 1}),(fun i => {i with io_csr_hgatp_changed := 1}),(fun i => {i with io_csr_priv_virt_changed := 1})].all fun f =>
  [1,2,3,7,8,9].all (fun n => cancel waitPath n f) && [6,8,9].all (fun n => cancel (bm 1) n f)
def resets := [0#171, -1#171].all fun seed =>
  let a := run [rst,z,req,z,mem,ret 0x53,hold 0x53] seed
  quiet a[0]! && quiet a[1]! && a[4]!.io_mem_req_valid == 1 && a[6]!.io_resp_valid == 1 && a[6]!.io_resp_bits_resp_gaf == 0
def config := (List.range 64).all fun k =>
  let bit := fun n => BitVec.ofNat 1 (k >>> n)
  let apply := fun i : Inputs => {i with io_csr_hgatp_mode := if bit 0 == 1 then 9 else 8, io_req_bits_l3Hit := bit 1, io_csr_mbmc_BME := bit 2, io_csr_mbmc_CMODE := bit 3, io_csr_mPBMTE := bit 4}
  let a := run ((jumpPath (cached 3 (bit 5))).map apply)
  let enabled := bit 2 == 1 && bit 3 == 0
  let b := run (([rst,req,z,mem,ret 0x53,hold 0x53,{(hold 0x53) with io_bitmap_req_ready := 1},{(hold 0x53) with io_bitmap_resp_valid := if enabled then 1 else 0},hold 0x53]).map apply)
  a[1]!.io_req_ready == 1 && a[4]!.io_resp_valid == 1 && a[4]!.io_resp_bits_resp_entry_level.toNat == (bit 5).toNat &&
  b[1]!.io_req_ready == 1 && b[3]!.io_mem_req_valid == 1 && b[3]!.io_refill_level == (if bit 0 == 1 && bit 1 == 0 then 3 else 2) &&
  (b[6]!.io_bitmap_req_valid == 1) == enabled && b[8]!.io_resp_valid == 1 && b[8]!.io_resp_bits_resp_gpf == 0
end Cases

namespace RTL2LeanGoals
/-- [FG-API/FC-REQUEST/CK-ACCEPT] Directed: Three-level acceptance, source and final identity -/
def goal_accept : Prop := (Cases.accept) = true

/-- [FG-WALK/FC-WALK/CK-WALK-ADDR] Directed: Three addresses, bad superpage, L1 hint and wide root -/
def goal_walk : Prop := (Cases.walk) = true

/-- [FG-MEM/FC-MEM/CK-MEM-HS] Directed: Stall before mask, suppression and retry -/
def goal_mask : Prop := (Cases.memCheck) = true

/-- [FG-MEM/FC-MEM/CK-PMP-FAULT] Directed: LD and MMIO refusal through GAF consumption -/
def goal_deny : Prop := (Cases.denied) = true

/-- [FG-BITMAP/FC-BITMAP/CK-BITMAP] Directed: Leaf bitmap stall, success and failure -/
def goal_bitmap : Prop := (Cases.bitmap) = true

/-- [FG-BITMAP/FC-JMP/CK-JMP] Directed: Eight lane indices and SP selection -/
def goal_jump : Prop := (Cases.jump) = true

/-- [FG-RESP/FC-RESPONSE/CK-RESP] Directed: Superpage stall, NAPOT and fault cleanup -/
def goal_response : Prop := (Cases.resp) = true

/-- [FG-RECOVERY/FC-RECOVERY/CK-FLUSH] Directed: Five causes during overlapping transactions and restart -/
def goal_flush : Prop := (Cases.flushes) = true

/-- [FG-RECOVERY/FC-RECOVERY/CK-RESET] Directed: Reset and first regular request from two initial states -/
def goal_reset : Prop := (Cases.resets) = true

/-- [FG-WALK/FC-WALK/CK-COVER-BOUNDARY] Directed: Levels 3 and 0, aligned and misaligned, three stalls -/
def goal_boundary : Prop := (Cases.walk && Cases.memCheck && Cases.bitmap && Cases.resp) = true

/-- [FG-CONFIG/FC-CONFIG/CK-COVER-CONFIG] Directed: 64 configuration bins, cached and normal traffic -/
def goal_config : Prop := (Cases.config) = true

/-- [FG-RECOVERY/FC-RECOVERY/CK-COVER-RECOVERY] Directed: Reset, refusal, bitmap failure and cancellation scenarios -/
def goal_recovery : Prop := (Cases.resets && Cases.denied && Cases.bitmap && Cases.flushes) = true

/-- [FG-WALK/FC-WALK/CK-WALK-ADDR] All states and inputs: PMP and memory address agree in the same sample -/
def goal_bus : Prop := ∀ (s : Model.State) (i : Model.Inputs), (Model.step s i).2.outputs.io_pmp_req_bits_addr = (Model.step s i).2.outputs.io_mem_req_bits_addr

/-- [FG-API/FC-REQUEST/CK-ACCEPT] All states and inputs: Response tag matches refill VPN -/
def goal_identity : Prop := ∀ (s : Model.State) (i : Model.Inputs), (Model.step s i).2.outputs.io_resp_bits_resp_entry_tag = (Model.step s i).2.outputs.io_refill_req_info_vpn

/-- [FG-BITMAP/FC-BITMAP/CK-BITMAP] All states and inputs: Bitmap VPN matches response context -/
def goal_vpn : Prop := ∀ (s : Model.State) (i : Model.Inputs), (Model.step s i).2.outputs.io_bitmap_req_bits_vpn = (Model.step s i).2.outputs.io_resp_bits_resp_entry_tag

end RTL2LeanGoals
