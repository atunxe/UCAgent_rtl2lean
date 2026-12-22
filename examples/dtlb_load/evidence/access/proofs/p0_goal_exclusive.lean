import Bridge
open Model RTL2Lean
namespace RTL2LeanProofs
set_option maxRecDepth 16000
set_option maxHeartbeats 8000000
private theorem p0_goal_exclusive_logic (u : Inputs) : (checks u).1 = true := by
  unfold checks
  bv_decide
theorem p0_goal_exclusive : p0_goal_exclusive_safe := by
  intro s i n _ _
  change (if true && !(checks (i n)).1 then Event.failed else Event.quiet) ≠ Event.failed
  rw [p0_goal_exclusive_logic]
  decide


end RTL2LeanProofs
