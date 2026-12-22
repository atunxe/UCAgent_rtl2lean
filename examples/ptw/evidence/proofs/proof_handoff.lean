import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_handoff : RTL2LeanGoals.goal_handoff := by
  intro s i
  exact ⟨rfl, rfl, rfl⟩
end RTL2LeanProofs
