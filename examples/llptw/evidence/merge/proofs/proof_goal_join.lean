import Verification
import Std.Tactic.BVDecide
namespace RTL2LeanProofs
set_option maxHeartbeats 2000000
theorem p0_goal_join : Model.p0_goal_join_safe := by
  intro s inputs n _ _
  simp [Model.p0_goal_join_holds, Model.frameAt, Model.step, getElem!_pos]
  <;> bv_decide
end RTL2LeanProofs
