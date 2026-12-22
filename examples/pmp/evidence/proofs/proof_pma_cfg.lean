import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_pma_cfg_vectors : RTL2LeanGoals.goal_pma_cfg_vectors := by
  unfold RTL2LeanGoals.goal_pma_cfg_vectors
  native_decide
end RTL2LeanProofs
