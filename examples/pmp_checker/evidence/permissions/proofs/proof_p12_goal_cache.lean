import support_all
import Verification
import Std.Tactic.BVDecide
theorem RTL2LeanProofs.p12_goal_cache : Model.p12_goal_cache_safe := by
  intro s xs n _ _
  unfold Model.p12_goal_cache_holds Model.frameAt
  rw [PermissionProof.clean]
  decide

