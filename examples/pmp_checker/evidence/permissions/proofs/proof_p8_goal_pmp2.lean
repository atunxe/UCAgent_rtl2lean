import support_all
import Verification
import Std.Tactic.BVDecide
theorem RTL2LeanProofs.p8_goal_pmp2 : Model.p8_goal_pmp2_safe := by
  intro s xs n _ _
  unfold Model.p8_goal_pmp2_holds Model.frameAt
  rw [PermissionProof.clean]
  decide

