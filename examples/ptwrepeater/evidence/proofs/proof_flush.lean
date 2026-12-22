import support_link
set_option maxRecDepth 32000
set_option maxHeartbeats 0
open Model RTL2Lean
open Link Spec Bridge
namespace RTL2LeanProofs
theorem lean_goal_flush : RTL2LeanGoals.goal_flush := by
  intro s a b c d
  exact ⟨advance s a b, fun h => cancel _ c d ((advance s a b).trans h)⟩
end RTL2LeanProofs
