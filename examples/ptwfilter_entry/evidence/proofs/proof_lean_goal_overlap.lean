import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_overlap : RTL2LeanGoals.goal_overlap := by
  unfold RTL2LeanGoals.goal_overlap; native_decide
end RTL2LeanProofs
