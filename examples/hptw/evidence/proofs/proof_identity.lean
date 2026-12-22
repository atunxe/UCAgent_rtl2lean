import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_identity : RTL2LeanGoals.goal_identity := by
  unfold RTL2LeanGoals.goal_identity
  intros; rfl
end RTL2LeanProofs
