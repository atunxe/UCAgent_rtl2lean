import StoreBridge
open Model RTL2Lean
namespace RTL2LeanProofs
set_option maxRecDepth 16000
theorem p0_goal_latency : p0_goal_latency_safe := by
  intro s i n h _
  change latency (stateAt s i n) (i n)
  cases n with
  | zero => simp only [latency, stateAt, start s h]; exact good
  | succ n => exact (after (stateAt s i n) (i n) (i (n+1))).1

end RTL2LeanProofs
