import Verification
namespace RTL2LeanGoals
/-- [FG-CORE/FC-ACCEPT/CK-ACCEPT-READY] For every state and input outside reset the presented request must fit the eight credits. -/
def goal_ready : Prop := ∀ (s : Model.State) (u : Model.Inputs), u.reset = 0 →
  ((Model.step s u).2.outputs.io_tlb_req_0_ready = 1 ↔
    (s.regs.extractLsb' 647 4).zeroExtend 5 + u.io_tlb_req_0_valid.zeroExtend 5 < 9)
end RTL2LeanGoals
