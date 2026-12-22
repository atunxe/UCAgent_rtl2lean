import Verification
namespace RTL2LeanProofs
set_option maxRecDepth 8192
theorem p0_goal_format : Model.p0_goal_format_safe := by
  intro s u n _ _
  simp [Model.p0_goal_format_holds, Model.frameAt, Model.step]
end RTL2LeanProofs
