import Verification
namespace RTL2LeanGoals
/-- [FG-CORE/FC-PMP/CK-PMP] PMP observes the complete memory address in every state. -/
def goal_address : Prop := ∀ s i, (Model.settle s i).2.io_pmp_req_bits_addr = (Model.settle s i).2.io_mem_req_bits_addr
/-- [FG-CORE/FC-REFILL/CK-REFILL] The response and refill agree on the transaction source and translation mode. -/
def goal_identity : Prop := ∀ s i, let o := (Model.settle s i).2; o.io_resp_bits_source = o.io_refill_req_info_source ∧ o.io_resp_bits_s2xlate = o.io_refill_req_info_s2xlate
/-- [FG-CORE/FC-LLPTW/CK-LLPTW] LLPTW and refill expose the same complete request identity. -/
def goal_handoff : Prop := ∀ s i, let o := (Model.settle s i).2; o.io_llptw_bits_req_info_vpn = o.io_refill_req_info_vpn ∧ o.io_llptw_bits_req_info_source = o.io_refill_req_info_source ∧ o.io_llptw_bits_req_info_s2xlate = o.io_refill_req_info_s2xlate
end RTL2LeanGoals
