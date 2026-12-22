import Bridge
open Model RTL2Lean
namespace RTL2LeanProofs
set_option maxRecDepth 16000
set_option maxHeartbeats 8000000
theorem p1_goal_reset : p1_goal_reset_safe := by
  intro s i n _ _
  let q := (stateAt s i n).regs.getLsbD
  let r := (i n).reset.getLsbD 0
  change ok (!r || !(((if r then false else q 8) || (if r then false else q 7)) ||
     ((if r then false else q 6) || (if r then false else q 5))))
  cases r <;> exact good

end RTL2LeanProofs
