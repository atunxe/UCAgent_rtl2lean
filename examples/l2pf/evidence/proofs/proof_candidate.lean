import support_pack
open Model RTL2Lean RTL2LeanGoals PF
set_option maxHeartbeats 0
set_option maxRecDepth 20000
namespace RTL2LeanProofs
theorem lean_goal_candidate : goal_candidate := by
  unfold goal_candidate
  intro s i
  conv => lhs; arg 3; whnf
  change (BitVec.ofNat 185 (pack _)).extractLsb' 0 38 = _
  rw [field _ (by decide)]
  simp only [List.drop, List.take, packed, show pack [] = 0 from rfl, hit, group, fire, cancel, Nat.reduceMul, Nat.reduceAdd] at *
  bv_decide
end RTL2LeanProofs
