import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_response : RTL2LeanGoals.goal_response := by
  unfold RTL2LeanGoals.goal_response
  native_decide
end RTL2LeanProofs
