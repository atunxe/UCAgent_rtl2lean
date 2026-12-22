import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_no_effect_vectors : RTL2LeanGoals.goal_no_effect_vectors := by
  unfold RTL2LeanGoals.goal_no_effect_vectors
  native_decide
end RTL2LeanProofs
