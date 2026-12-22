import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_pmp_lock_vectors : RTL2LeanGoals.goal_pmp_lock_vectors := by
  unfold RTL2LeanGoals.goal_pmp_lock_vectors
  native_decide
end RTL2LeanProofs
