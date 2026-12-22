import support_all
import Verification
import Std.Tactic.BVDecide
theorem RTL2LeanProofs.p7_goal_pmp1 : Model.p7_goal_pmp1_safe := by
  intro s xs n _ _
  unfold Model.p7_goal_pmp1_holds Model.frameAt
  rw [PermissionProof.clean]
  decide

