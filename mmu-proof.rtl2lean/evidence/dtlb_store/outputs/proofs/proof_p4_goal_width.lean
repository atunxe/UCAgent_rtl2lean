import StoreBridge
open Model RTL2Lean
namespace RTL2LeanProofs
set_option maxRecDepth 16000
theorem p4_goal_width : p4_goal_width_safe := by
  intro _ _ _ _ _
  exact good

end RTL2LeanProofs
