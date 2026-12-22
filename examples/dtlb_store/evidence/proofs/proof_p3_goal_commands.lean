import StoreBridge
open Model RTL2Lean
namespace RTL2LeanProofs
set_option maxRecDepth 16000
theorem p3_goal_commands : p3_goal_commands_safe := by
  intro s i n h _
  change cmds (stateAt s i n) (i n)
  cases n with
  | zero => simp only [cmds, stateAt, start s h]; exact good
  | succ n => exact (after (stateAt s i n) (i n) (i (n+1))).2

end RTL2LeanProofs
