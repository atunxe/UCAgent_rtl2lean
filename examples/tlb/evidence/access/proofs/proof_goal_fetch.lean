import LeanGoals
import Std.Tactic.BVDecide
namespace RTL2LeanProofs
set_option maxHeartbeats 0
set_option maxRecDepth 16000
private theorem one (b : Bool) : BitVec.ofNat 1 (RTL2Lean.pack [b]) = BitVec.ofBool b := by cases b <;> decide
theorem lean_goal_fetch : RTL2LeanGoals.goal_fetch := by
  unfold RTL2LeanGoals.goal_fetch
  intro i
  simp only [Model.step, one]
  bv_decide
end RTL2LeanProofs
