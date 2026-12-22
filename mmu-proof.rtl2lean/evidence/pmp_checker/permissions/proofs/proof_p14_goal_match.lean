import support_all
import Verification
import Std.Tactic.BVDecide
theorem RTL2LeanProofs.p14_goal_match : Model.p14_goal_match_safe := by
  intro s xs n _ _
  unfold Model.p14_goal_match_holds Model.frameAt
  rw [PermissionProof.clean]
  decide

