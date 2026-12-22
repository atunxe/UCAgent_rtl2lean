import support_link
set_option maxRecDepth 32000
set_option maxHeartbeats 0
open Model RTL2Lean
open Link Spec Bridge
namespace RTL2LeanProofs
theorem lean_goal_req_accept : RTL2LeanGoals.goal_req_accept := by
  intro s i j hi hj
  rw [reqReady (nxt s i), reqNext, reqData]
  constructor
  · intro a b
    have v : (out s i).io_ptw_req_0_valid.getLsbD 0 = false := by
      rw [reqFire,reqReady,Bool.and_eq_true] at a
      have hv := a.1
      cases e : (out s i).io_ptw_req_0_valid.getLsbD 0 <;> simp only [e] at hv <;> first | rfl | contradiction
    simp only [a,b,hi,hj,v]; simp
  · intro a b; simp only [a,b,hi,hj]; simp
end RTL2LeanProofs
