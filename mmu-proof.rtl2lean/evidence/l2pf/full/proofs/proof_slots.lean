import support_pack
open Model RTL2Lean RTL2LeanGoals PF
set_option maxHeartbeats 0
set_option maxRecDepth 20000
namespace RTL2LeanProofs
theorem lean_goal_slots : goal_slots := by
  unfold goal_slots
  intro s i
  intro h
  refine ⟨?_, ?_, ?_, ?_⟩
  all_goals unfold slot
  · conv => lhs; arg 3; whnf
    change (BitVec.ofNat 185 (pack _)).extractLsb' 38 35 = _
    rw [field _ (by decide)]
    simp only [List.drop, List.take, packed, show pack [] = 0 from rfl, hit, group, fire, cancel, Nat.reduceMul, Nat.reduceAdd] at *
    bv_decide
  · conv => lhs; arg 3; whnf
    change (BitVec.ofNat 185 (pack _)).extractLsb' 73 35 = _
    rw [field _ (by decide)]
    simp only [List.drop, List.take, packed, show pack [] = 0 from rfl, hit, group, fire, cancel, Nat.reduceMul, Nat.reduceAdd] at *
    bv_decide
  · conv => lhs; arg 3; whnf
    change (BitVec.ofNat 185 (pack _)).extractLsb' 108 35 = _
    rw [field _ (by decide)]
    simp only [List.drop, List.take, packed, show pack [] = 0 from rfl, hit, group, fire, cancel, Nat.reduceMul, Nat.reduceAdd] at *
    bv_decide
  · conv => lhs; arg 3; whnf
    change (BitVec.ofNat 185 (pack _)).extractLsb' 143 35 = _
    rw [field _ (by decide)]
    simp only [List.drop, List.take, packed, show pack [] = 0 from rfl, hit, group, fire, cancel, Nat.reduceMul, Nat.reduceAdd] at *
    bv_decide
end RTL2LeanProofs
