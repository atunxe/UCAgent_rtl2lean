import support_link
set_option maxRecDepth 32000
set_option maxHeartbeats 0
open Model RTL2Lean
open Link Spec Bridge
namespace RTL2LeanProofs
theorem lean_goal_race : RTL2LeanGoals.goal_race := by
  intro s i j h
  refine ⟨cancel s i j h, ?_⟩
  intro hr; simp only [reqValid,respValid,hr]; simp
end RTL2LeanProofs
