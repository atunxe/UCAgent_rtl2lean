import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_req_accept : RTL2LeanGoals.goal_req_accept := by
  unfold RTL2LeanGoals.goal_req_accept
  native_decide
end RTL2LeanProofs
