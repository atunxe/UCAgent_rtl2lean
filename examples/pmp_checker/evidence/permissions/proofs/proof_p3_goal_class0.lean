import support_all
import Verification
import Std.Tactic.BVDecide
theorem RTL2LeanProofs.p3_goal_class0 : Model.p3_goal_class0_safe := by
  intro s xs n _ _
  unfold Model.p3_goal_class0_holds Model.frameAt
  rw [PermissionProof.clean]
  decide

