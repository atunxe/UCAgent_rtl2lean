import Verification
import Std.Tactic.BVDecide
namespace RTL2LeanProofs
set_option maxHeartbeats 2000000
theorem p1_goal_permission : Model.p1_goal_permission_safe := by
  intro s inputs n _ _
  simp [Model.p1_goal_permission_holds, Model.frameAt, Model.step, getElem!_pos]
  <;> bv_decide
end RTL2LeanProofs
