import Bridge
open Model RTL2Lean
namespace RTL2LeanProofs
set_option maxRecDepth 16000
set_option maxHeartbeats 8000000
theorem p0_goal_slots : p0_goal_slots_safe := by
  intro s i n h _
  change timing (stateAt s i n) (i n)
  cases n with
  | zero => simp only [timing, stateAt, start s h]; exact good
  | succ n =>
    rw [stateAt]
    simp only [timing, bridge, BitVec.getLsbD_ofNat, packBit]
    cases hr : (i (n+1)).reset.getLsbD 0 <;> simp [next, List.getD, hr, good]


end RTL2LeanProofs
