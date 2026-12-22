import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_deny : RTL2LeanGoals.goal_deny := by
  unfold RTL2LeanGoals.goal_deny
  native_decide
end RTL2LeanProofs
