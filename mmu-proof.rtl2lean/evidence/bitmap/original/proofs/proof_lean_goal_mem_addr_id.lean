import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_mem_addr_id : RTL2LeanGoals.goal_mem_addr_id := by
  unfold RTL2LeanGoals.goal_mem_addr_id
  native_decide
end RTL2LeanProofs
