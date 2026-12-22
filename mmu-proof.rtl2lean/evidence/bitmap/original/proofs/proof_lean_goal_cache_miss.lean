import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_cache_miss : RTL2LeanGoals.goal_cache_miss := by
  unfold RTL2LeanGoals.goal_cache_miss
  native_decide
end RTL2LeanProofs
