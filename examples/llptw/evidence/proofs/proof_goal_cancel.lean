import Verification
import Std.Tactic.BVDecide
namespace RTL2LeanProofs
set_option maxHeartbeats 2000000
theorem p1_goal_cancel : Model.p1_goal_cancel_safe := by
  intro s inputs n _ _
  simp [Model.p1_goal_cancel_holds, Model.frameAt, Model.step, getElem!_pos]
  <;> bv_decide
end RTL2LeanProofs
