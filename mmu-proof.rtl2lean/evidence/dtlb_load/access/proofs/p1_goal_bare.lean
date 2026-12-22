import Bridge
open Model RTL2Lean
namespace RTL2LeanProofs
set_option maxRecDepth 16000
set_option maxHeartbeats 8000000
private theorem p1_goal_bare_logic (u : Inputs) : (checks u).2 = true := by
  unfold checks
  bv_decide
theorem p1_goal_bare : p1_goal_bare_safe := by
  intro s i n _ _
  change (if true && !(checks (i n)).2 then Event.failed else Event.quiet) ≠ Event.failed
  rw [p1_goal_bare_logic]
  decide

end RTL2LeanProofs
