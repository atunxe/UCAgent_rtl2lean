import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_resp_order : RTL2LeanGoals.goal_resp_order := by
  unfold RTL2LeanGoals.goal_resp_order
  native_decide
end RTL2LeanProofs
