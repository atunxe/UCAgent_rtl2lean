import support_link
set_option maxRecDepth 32000
set_option maxHeartbeats 0
open Model RTL2Lean
open Link Spec Bridge
namespace RTL2LeanProofs
theorem lean_goal_req_hold : RTL2LeanGoals.goal_req_hold := by
  intro s i j hv
  rw [reqReady,reqNext,reqData]
  have h : reqFire s i = false := by rw [reqFire,reqReady,hv]; rfl
  have hr : i.reset.getLsbD 0 = false := by rw [reqValid] at hv; split at hv <;> simp_all
  simp [hv,hr,h]; intros; simp_all
end RTL2LeanProofs
