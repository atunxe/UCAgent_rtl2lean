import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_mem_resp_data : RTL2LeanGoals.goal_mem_resp_data := by
  unfold RTL2LeanGoals.goal_mem_resp_data
  native_decide
end RTL2LeanProofs
