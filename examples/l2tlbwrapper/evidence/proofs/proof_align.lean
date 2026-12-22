import Verification
namespace RTL2LeanProofs
theorem p2_goal_align : Model.p2_goal_align_safe := by
  intro s u n _ _
  change RTL2Lean.Event.quiet ≠ .failed
  decide
end RTL2LeanProofs
