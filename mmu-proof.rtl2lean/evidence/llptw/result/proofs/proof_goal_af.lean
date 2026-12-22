import Verification
import Std.Tactic.BVDecide
namespace RTL2LeanProofs
set_option maxHeartbeats 8000000
private theorem mux (a b c : Bool) : (if a then b else c) = ((a && b) || (!a && c)) := by cases a <;> simp
theorem p0_goal_af : Model.p0_goal_af_safe := by
  intro s inputs n _ _
  simp only [Model.p0_goal_af_holds, Model.frameAt, Model.step, mux]
  simp [getElem!_pos]
  <;> bv_decide
end RTL2LeanProofs
