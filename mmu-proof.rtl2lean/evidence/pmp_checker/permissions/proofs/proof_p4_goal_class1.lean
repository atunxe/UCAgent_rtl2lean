import support_all
import Verification
import Std.Tactic.BVDecide
theorem RTL2LeanProofs.p4_goal_class1 : Model.p4_goal_class1_safe := by
  intro s xs n _ _
  unfold Model.p4_goal_class1_holds Model.frameAt
  rw [PermissionProof.clean]
  decide

