import support_all
import Verification
import Std.Tactic.BVDecide
theorem RTL2LeanProofs.p13_goal_atom : Model.p13_goal_atom_safe := by
  intro s xs n _ _
  unfold Model.p13_goal_atom_holds Model.frameAt
  rw [PermissionProof.clean]
  decide

