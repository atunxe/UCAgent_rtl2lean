import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_cfg_bma : RTL2LeanGoals.goal_cfg_bma := by
  unfold RTL2LeanGoals.goal_cfg_bma
  native_decide
end RTL2LeanProofs
