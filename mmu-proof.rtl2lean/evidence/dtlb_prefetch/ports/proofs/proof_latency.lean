import support_history
namespace RTL2LeanProofs
theorem p0_goal_latency : Model.p0_goal_latency_safe := by
  intro s u n h _
  exact (History.safe _ (u n) (History.reach s u n h)).1
end RTL2LeanProofs
