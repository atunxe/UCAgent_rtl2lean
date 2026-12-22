import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_boundary : RTL2LeanGoals.goal_boundary := by
  unfold RTL2LeanGoals.goal_boundary
  native_decide
end RTL2LeanProofs
