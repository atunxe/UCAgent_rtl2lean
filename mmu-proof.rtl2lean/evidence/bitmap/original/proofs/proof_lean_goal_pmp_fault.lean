import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_pmp_fault : RTL2LeanGoals.goal_pmp_fault := by
  unfold RTL2LeanGoals.goal_pmp_fault
  native_decide
end RTL2LeanProofs
