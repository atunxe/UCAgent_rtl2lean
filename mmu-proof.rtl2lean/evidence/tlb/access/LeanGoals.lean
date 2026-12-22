import Verification
open Model
namespace RTL2LeanGoals
/-- [FG-CORE/FC-FAULT/CK-FAULT] Arbitrary instruction fetch: stage eligibility, AF priority, U/S, execute and accessed permissions, fake and nonleaf PTEs. -/
def goal_fetch : Prop := ∀ i : Inputs, i.io_in_info_cmd = 2 → i.io_in_info_ifetch = 1 →
  let o := (step (initialState 0) i).2.outputs
  let s1 := i.io_in_info_s2xlate != 2
  let s2 := i.io_in_info_s2xlate.getLsbD 1
  let en := i.io_in_info_translateEnable == 1
  let af := en && ((s1 && i.io_in_perm_af == 1) || (s2 && i.io_in_gPerm_af == 1))
  let special := i.io_in_perm_af == 0 && i.io_in_perm_pf == 0 &&
    (if i.io_in_perm_v == 0 then s1 else i.io_in_perm_r == 0 && i.io_in_perm_w == 0 && i.io_in_perm_x == 0)
  let priv := (i.io_in_info_mode == 0 && i.io_in_perm_u == 0) || (i.io_in_info_mode == 1 && i.io_in_perm_u == 1)
  let pf := en && s1 && !af && !special && (priv || i.io_in_perm_pf == 1 || i.io_in_perm_a == 0 || i.io_in_perm_x == 0)
  let gp := en && s2 && !af && !pf && (i.io_in_gPerm_pf == 1 || i.io_in_gPerm_a == 0 || i.io_in_gPerm_x == 0)
  o.io_out_excp_pf_instr = BitVec.ofBool pf ∧ o.io_out_excp_gpf_instr = BitVec.ofBool gp ∧
  o.io_out_excp_af_instr = BitVec.ofBool af ∧ o.io_out_isForVSnonLeafPTE = BitVec.ofBool special
end RTL2LeanGoals
