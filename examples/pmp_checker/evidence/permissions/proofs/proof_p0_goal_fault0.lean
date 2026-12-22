import support_all
import Verification
import Std.Tactic.BVDecide
theorem RTL2LeanProofs.p0_goal_fault0 : Model.p0_goal_fault0_safe := by
  intro s xs n _ _
  unfold Model.p0_goal_fault0_holds Model.frameAt
  rw [PermissionProof.clean]
  decide

