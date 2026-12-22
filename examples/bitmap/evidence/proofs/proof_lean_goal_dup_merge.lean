import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_dup_merge : RTL2LeanGoals.goal_dup_merge := by
  unfold RTL2LeanGoals.goal_dup_merge
  native_decide
end RTL2LeanProofs
