import support_link
set_option maxRecDepth 32000
set_option maxHeartbeats 0
open Model RTL2Lean
open Link Spec Bridge
namespace RTL2LeanProofs
theorem lean_goal_resp_hold : RTL2LeanGoals.goal_resp_hold := by
  intro s i j hv
  rw [respReady,respNext,respData]
  have h : respFire s i = false := by rw [respFire,respReady,hv]; rfl
  have hr : i.reset.getLsbD 0 = false := by rw [respValid] at hv; split at hv <;> simp_all
  simp [hv,hr,h]; intros; simp_all
end RTL2LeanProofs
