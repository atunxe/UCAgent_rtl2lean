import support_all
import Verification
import Std.Tactic.BVDecide
theorem RTL2LeanProofs.p5_goal_class2 : Model.p5_goal_class2_safe := by
  intro s xs n _ _
  unfold Model.p5_goal_class2_holds Model.frameAt
  rw [PermissionProof.clean]
  decide

