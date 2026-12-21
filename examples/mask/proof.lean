import Verification
namespace RTL2LeanProofs
open Model
theorem p0_goal_mask : p0_goal_mask_safe := by
  intro s u n _ _
  simp [p0_goal_mask_holds, frameAt, step]
  <;> intro h _ <;> exact h
end RTL2LeanProofs
