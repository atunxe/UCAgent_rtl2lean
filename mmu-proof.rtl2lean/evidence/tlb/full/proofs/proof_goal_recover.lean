import LeanGoals
import Std.Tactic.BVDecide
namespace RTL2LeanProofs
set_option maxHeartbeats 0
set_option maxRecDepth 16000
theorem lean_goal_recover : RTL2LeanGoals.goal_recover := by
  unfold RTL2LeanGoals.goal_recover
  native_decide
end RTL2LeanProofs
