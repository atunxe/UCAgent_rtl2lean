import Verification
import Std.Tactic.BVDecide
namespace RTL2LeanProofs
set_option maxHeartbeats 2000000
theorem p0_goal_pmp : Model.p0_goal_pmp_safe := by
  intro s inputs n _ _
  simp [Model.p0_goal_pmp_holds, Model.frameAt, Model.step, getElem!_pos]
  <;> bv_decide
end RTL2LeanProofs
