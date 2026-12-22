import Verification
namespace RTL2LeanProofs
set_option maxRecDepth 10000
set_option maxHeartbeats 0
theorem p0_goal_fault : Model.p0_goal_fault_safe := by
  intro s u n _ _
  simp [Model.p0_goal_fault_holds, Model.frameAt, Model.step]
  bv_decide
end RTL2LeanProofs
