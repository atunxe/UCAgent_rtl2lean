import support_gates
open Model RTL2Lean RTL2LeanRegisterBridge PTWProjection
namespace RTL2LeanProofs
set_option maxHeartbeats 0
set_option maxRecDepth 65536
private theorem fast_transfer (v : Nat → Bool) (zero : v 0 = false) (one : v 1 = true)
    (h5819 : v 5819 = evaluateGate .notGate (v 437) (v 0) (v 0))
    (h7794 : v 7794 = evaluateGate .andGate (v 128) (v 4947) (v 0))
    (h8226 : v 8226 = evaluateGate .andGate (v 5819) (v 4947) (v 0))
    (h9290 : v 9290 = evaluateGate .muxGate (v 437) (v 0) (v 7794))
    (h9515 : v 9515 = evaluateGate .andGate (v 8226) (v 128) (v 0))
    : v 9515 = v 9290 := by
  simp only [evaluateGate] at *
  bv_decide
private def fast_Inv (s : State) : Prop := current_15 s = true → current_16 s = current_703 s
private theorem fast_preserve (s : State) (u : Inputs) (_h : fast_Inv s) : fast_Inv (step s u).1 := by
  have result := fast_transfer (fun i => (ws s u)[i]!) (seed0 s u) (seed1 s u)
    (eqn s u 4629 ⟨.notGate,437,0,0⟩ (by native_decide))
    (eqn s u 6604 ⟨.andGate,128,4947,0⟩ (by native_decide))
    (eqn s u 7036 ⟨.andGate,5819,4947,0⟩ (by native_decide))
    (eqn s u 8100 ⟨.muxGate,437,0,7794⟩ (by native_decide))
    (eqn s u 8325 ⟨.andGate,8226,128,0⟩ (by native_decide))
  unfold fast_Inv at *
  rw [next_16, next_703, same]
  exact fun _ => result
private theorem fast_start (s : State) (h : init s) : fast_Inv s := by
  unfold init at h
  simp only [fast_Inv, current_15, current_16, current_703]
  bv_decide
private theorem fast_safe (s : State) (u : Inputs) (h : fast_Inv s) : p6_goal_fast_requires_previous_failure s u = false := by
  simp only [fast_Inv, current_15, current_16, current_703] at h
  unfold p6_goal_fast_requires_previous_failure
  bv_decide
theorem p6_goal_fast_requires_previous : Model.p6_goal_fast_requires_previous_safe := by
  intro s inputs n hi _
  have h : ∀ k, fast_Inv (stateAt s inputs k) := by
    intro k
    induction k with
    | zero => exact fast_start s hi
    | succ k ih => exact fast_preserve _ _ ih
  exact (p6_goal_fast_requires_previous_projection _ _).mpr (fast_safe _ _ (h n))
end RTL2LeanProofs
