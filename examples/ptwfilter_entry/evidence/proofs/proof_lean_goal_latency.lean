import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_latency : RTL2LeanGoals.goal_latency := by
  unfold RTL2LeanGoals.goal_latency; native_decide
end RTL2LeanProofs
