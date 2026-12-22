import Verification
import Std.Tactic.BVDecide
namespace RTL2LeanProofs
set_option maxHeartbeats 2000000
theorem p2_goal_notice : Model.p2_goal_notice_safe := by
  intro s inputs n _ _
  simp [Model.p2_goal_notice_holds, Model.frameAt, Model.step, getElem!_pos]
  <;> bv_decide
end RTL2LeanProofs
