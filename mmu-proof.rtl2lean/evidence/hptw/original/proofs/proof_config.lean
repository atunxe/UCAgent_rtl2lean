import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_config : RTL2LeanGoals.goal_config := by
  unfold RTL2LeanGoals.goal_config
  native_decide
end RTL2LeanProofs
