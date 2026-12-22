import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_cache_hit : RTL2LeanGoals.goal_cache_hit := by
  unfold RTL2LeanGoals.goal_cache_hit
  native_decide
end RTL2LeanProofs
