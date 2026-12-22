import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_req_ready : RTL2LeanGoals.goal_req_ready := by
  unfold RTL2LeanGoals.goal_req_ready
  native_decide
end RTL2LeanProofs
