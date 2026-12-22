import support_all
import Verification
import Std.Tactic.BVDecide
theorem RTL2LeanProofs.p10_goal_pma1 : Model.p10_goal_pma1_safe := by
  intro s xs n _ _
  unfold Model.p10_goal_pma1_holds Model.frameAt
  rw [PermissionProof.clean]
  decide

