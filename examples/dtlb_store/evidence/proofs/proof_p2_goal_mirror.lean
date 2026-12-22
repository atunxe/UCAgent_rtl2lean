import StoreBridge
open Model RTL2Lean
namespace RTL2LeanProofs
set_option maxRecDepth 16000
theorem p2_goal_mirror : p2_goal_mirror_safe := by
  intro _ _ _ _ _
  exact good

end RTL2LeanProofs
