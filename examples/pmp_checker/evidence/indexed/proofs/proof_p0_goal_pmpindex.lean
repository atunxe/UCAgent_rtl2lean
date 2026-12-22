import support_all
import Verification
import Std.Tactic.BVDecide
theorem RTL2LeanProofs.p0_goal_pmpindex : Model.p0_goal_pmpindex_safe := by
  intro s xs n _ _
  unfold Model.p0_goal_pmpindex_holds Model.frameAt
  rw [PermissionProof.clean]
  decide

