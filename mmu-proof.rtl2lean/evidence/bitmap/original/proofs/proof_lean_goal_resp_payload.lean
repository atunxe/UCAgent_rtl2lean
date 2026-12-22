import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_resp_payload : RTL2LeanGoals.goal_resp_payload := by
  unfold RTL2LeanGoals.goal_resp_payload
  native_decide
end RTL2LeanProofs
