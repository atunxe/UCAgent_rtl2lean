import support_all
import Verification
import Std.Tactic.BVDecide
theorem RTL2LeanProofs.p2_goal_fault2 : Model.p2_goal_fault2_safe := by
  intro s xs n _ _
  unfold Model.p2_goal_fault2_holds Model.frameAt
  rw [PermissionProof.clean]
  decide

