import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_pma_addr_vectors : RTL2LeanGoals.goal_pma_addr_vectors := by
  unfold RTL2LeanGoals.goal_pma_addr_vectors
  native_decide
end RTL2LeanProofs
