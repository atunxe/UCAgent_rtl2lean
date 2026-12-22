import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_identity : RTL2LeanGoals.goal_identity := by
  intro s i
  exact ⟨rfl, rfl⟩
end RTL2LeanProofs
