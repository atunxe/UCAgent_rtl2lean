import support_all
import Verification
import Std.Tactic.BVDecide
theorem RTL2LeanProofs.p6_goal_pmp0 : Model.p6_goal_pmp0_safe := by
  intro s xs n _ _
  unfold Model.p6_goal_pmp0_holds Model.frameAt
  rw [PermissionProof.clean]
  decide

