import support_all
import Verification
import Std.Tactic.BVDecide
theorem RTL2LeanProofs.p11_goal_pma2 : Model.p11_goal_pma2_safe := by
  intro s xs n _ _
  unfold Model.p11_goal_pma2_holds Model.frameAt
  rw [PermissionProof.clean]
  decide

