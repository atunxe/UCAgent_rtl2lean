import support_byte
open Model B ByteProof
namespace RTL2LeanProofs
set_option maxHeartbeats 4000000
set_option maxRecDepth 4096
theorem lean_goal_capture : RTL2LeanGoals.goal_capture := by
  intro s x
  cases s
  cases x
  simp only [edge, asyncEq, concrete, cfg, lock, enabled, visible, norm, pack13, pack1, pack2, if_true, Bool.false_eq_true, if_false]
  bv_decide
end RTL2LeanProofs
