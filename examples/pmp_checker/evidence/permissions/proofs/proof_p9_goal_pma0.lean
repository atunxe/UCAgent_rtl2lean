import support_all
import Verification
import Std.Tactic.BVDecide
theorem RTL2LeanProofs.p9_goal_pma0 : Model.p9_goal_pma0_safe := by
  intro s xs n _ _
  unfold Model.p9_goal_pma0_holds Model.frameAt
  rw [PermissionProof.clean]
  decide

