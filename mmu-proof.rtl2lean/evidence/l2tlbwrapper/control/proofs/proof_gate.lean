import Verification
namespace RTL2LeanProofs
theorem p3_goal_gate : Model.p3_goal_gate_safe := by
  intro s u n _ _
  let f := (u n).flush.getLsbD 0
  let w := (u n)._wfiReq_delay_io_out.getLsbD 0
  let v := (u n)._mem_arb_io_out_valid.getLsbD 0
  change (if (true && !(!(((v && !f) && !w) && (f || w)))) then RTL2Lean.Event.failed else .quiet) ≠ .failed
  cases hf : f <;> cases hw : w <;> cases hv : v <;> decide
end RTL2LeanProofs
