import support_all
import Verification
import Std.Tactic.BVDecide
theorem RTL2LeanProofs.p1_goal_pmaindex : Model.p1_goal_pmaindex_safe := by
  intro s xs n _ _
  unfold Model.p1_goal_pmaindex_holds Model.frameAt
  rw [PermissionProof.clean]
  decide

