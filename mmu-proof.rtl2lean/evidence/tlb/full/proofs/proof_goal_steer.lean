import LeanGoals
import Std.Tactic.BVDecide
namespace RTL2LeanProofs
set_option maxHeartbeats 0
set_option maxRecDepth 16000
theorem lean_goal_steer : RTL2LeanGoals.goal_steer := by
  unfold RTL2LeanGoals.goal_steer
  native_decide
end RTL2LeanProofs
