import support_link
set_option maxRecDepth 32000
set_option maxHeartbeats 0
open Model RTL2Lean
open Link Spec Bridge
namespace RTL2LeanProofs
theorem lean_goal_resp_accept : RTL2LeanGoals.goal_resp_accept := by
  intro s i j hi hj
  rw [respReady (nxt s i), respNext, respData]
  constructor
  · intro a b
    have v : (out s i).io_tlb_resp_valid.getLsbD 0 = false := by
      rw [respFire,respReady,Bool.and_eq_true] at a
      have hv := a.1
      cases e : (out s i).io_tlb_resp_valid.getLsbD 0 <;> simp only [e] at hv <;> first | rfl | contradiction
    simp only [a,b,hi,hj,v]; simp
  · intro a b; simp only [a,b,hi,hj]; simp
end RTL2LeanProofs
