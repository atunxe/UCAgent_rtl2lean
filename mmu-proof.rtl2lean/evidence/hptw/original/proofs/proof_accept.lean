import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_accept : RTL2LeanGoals.goal_accept := by
  unfold RTL2LeanGoals.goal_accept
  native_decide
end RTL2LeanProofs
