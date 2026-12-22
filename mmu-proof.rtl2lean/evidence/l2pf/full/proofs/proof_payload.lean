import support_pack
open Model RTL2Lean RTL2LeanGoals PF
set_option maxHeartbeats 0
set_option maxRecDepth 20000
namespace RTL2LeanProofs
theorem lean_goal_payload : goal_payload := by
  unfold goal_payload
  intro s i
  conv => lhs; whnf
  change BitVec.ofNat 38 (pack _) = _
  simp only [List.drop, List.take, packed, show pack [] = 0 from rfl, hit, group, fire, cancel, Nat.reduceMul, Nat.reduceAdd] at *
  bv_decide
end RTL2LeanProofs
