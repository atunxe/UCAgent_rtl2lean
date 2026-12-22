import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_cover_boundary_vectors : RTL2LeanGoals.goal_cover_boundary_vectors := by
  unfold RTL2LeanGoals.goal_cover_boundary_vectors
  native_decide
end RTL2LeanProofs
