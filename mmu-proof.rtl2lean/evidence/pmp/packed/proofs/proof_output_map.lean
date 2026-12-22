import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_output_map_vectors : RTL2LeanGoals.goal_output_map_vectors := by
  unfold RTL2LeanGoals.goal_output_map_vectors
  native_decide
end RTL2LeanProofs
