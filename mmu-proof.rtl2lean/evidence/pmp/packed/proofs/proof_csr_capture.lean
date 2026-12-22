import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_csr_capture_vectors : RTL2LeanGoals.goal_csr_capture_vectors := by
  unfold RTL2LeanGoals.goal_csr_capture_vectors
  native_decide
end RTL2LeanProofs
