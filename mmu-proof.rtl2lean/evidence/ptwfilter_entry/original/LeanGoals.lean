import Verification
open Model
namespace EntryScenarios
def idle : Inputs := default
def rst : Inputs := { idle with reset := 1 }
def fire : Inputs := { idle with io_ptw_req_0_ready := 1 }
def four (k : Nat) : Inputs := { idle with
  io_tlb_req_0_valid := 1, io_tlb_req_0_bits_vpn := BitVec.ofNat 38 (3-k),
  io_tlb_req_1_valid := 1, io_tlb_req_1_bits_vpn := BitVec.ofNat 38 (7-k),
  io_tlb_req_2_valid := 1, io_tlb_req_2_bits_vpn := BitVec.ofNat 38 (11-k),
  io_tlb_req_3_valid := 1, io_tlb_req_3_bits_vpn := BitVec.ofNat 38 (15-k) }
def fill := [rst,idle,four 0,idle,four 1,idle,four 2,idle,four 3,idle]
def outputs (xs : List Inputs) := (runPrefix (initialState 0) xs).map Frame.outputs
def lastOut (xs : List Inputs) := (outputs xs).getLast!
def fast (k : Nat) : Inputs := { idle with
  io_fastResp_valid := 1,
  io_fastResp_bits_s1_entry_tag := BitVec.ofNat 35 (k/8), io_fastResp_bits_s1_addr_low := BitVec.ofNat 3 k }
def response : Inputs := { idle with io_ptw_resp_valid := 1, io_ptw_resp_bits_s1_entry_level := 1 }
def duplicate : Inputs := { idle with
  io_tlb_req_0_valid := 1, io_tlb_req_1_valid := 1,
  io_tlb_req_2_valid := 1, io_tlb_req_3_valid := 1 }
def cleared (o : Outputs) := o.io_ptw_req_0_valid == 0 && o.io_hint_resp_valid == 0 && o.io_refill == 0 && o.io_fastHint_valid == 0
end EntryScenarios
open EntryScenarios
namespace RTL2LeanGoals
/-- [FG-CORE/FC-BEHAVIOR/CK-HINT] For every state and input the completion valid equals refill. -/
def goal_valid_equal : Prop := ∀ s u, (step s u).2.outputs.io_hint_resp_valid = (step s u).2.outputs.io_refill
/-- [FG-CORE/FC-ISSUE/CK-ISSUE] Scenario: issue all sixteen unique VPNs descending exactly once. -/
def goal_drain : Prop :=
  let os := (outputs (fill ++ List.replicate 17 fire)).drop fill.length
  ((List.range 16).all fun i => os[i]!.io_ptw_req_0_valid == 1 && os[i]!.io_ptw_req_0_bits_vpn.toNat == 15-i && os[i]!.io_ptw_req_0_bits_s2xlate == 0) = true ∧ os[16]!.io_ptw_req_0_valid = 0
/-- [FG-CORE/FC-BEHAVIOR/CK-ACCEPT] Scenario: four identical lookups allocate once in slot three and reuse it. -/
def goal_duplicate : Prop :=
  let os := outputs [rst,idle,duplicate,idle,duplicate,fire,idle]
  os[2]!.io_hint_req_0_id = 3 ∧ os[2]!.io_hint_req_1_id = 3 ∧ os[2]!.io_hint_req_2_id = 3 ∧ os[4]!.io_hint_req_0_id = 3 ∧ os[5]!.io_ptw_req_0_valid = 1 ∧ os[6]!.io_ptw_req_0_valid = 0
/-- [FG-CORE/FC-BEHAVIOR/CK-FAST] Scenario: test each resident slot, a miss, and flush on either frame. -/
def goal_latency : Prop :=
  ((List.range 16).all fun i =>
    let os := (outputs (fill ++ [fast i,idle,idle])).drop fill.length
    os[0]!.io_fastHint_valid == 0 && os[1]!.io_fastHint_valid == 1 && os[1]!.io_fastHint_bits_id.toNat == i && os[2]!.io_fastHint_valid == 0) = true ∧
  (lastOut (fill ++ [fast 16,idle])).io_fastHint_valid = 0 ∧
  (lastOut (fill ++ [{fast 5 with io_flush := 1},idle])).io_fastHint_valid = 0 ∧
  (lastOut (fill ++ [fast 5,{idle with io_flush := 1}])).io_fastHint_valid = 0
/-- [FG-CORE/FC-BEHAVIOR/CK-REFILL] Scenario: large page retires sixteen, with a simultaneous issue. -/
def goal_large : Prop :=
  let os := (outputs (fill ++ [fire,{response with io_ptw_req_0_ready := 1},idle,response])).drop fill.length
  os[1]!.io_refill = 1 ∧ os[1]!.io_ptw_req_0_valid = 1 ∧ os[1]!.io_hint_resp_bits_id = 15 ∧ os[1]!.io_hint_resp_bits_replay_all = 1 ∧ cleared os[2]! = true ∧ cleared os[3]! = true
/-- [FG-CORE/FC-BEHAVIOR/CK-SUPPRESS] Scenario: one large response suppresses four distinct requests. -/
def goal_overlap : Prop :=
  let os := outputs [rst,idle,{four 0 with io_ptw_resp_valid := 1, io_ptw_resp_bits_s1_entry_level := 1},idle,response]
  os[2]!.io_hint_req_0_full = 1 ∧ os[2]!.io_hint_req_1_full = 1 ∧ os[2]!.io_hint_req_2_full = 1 ∧ cleared os[3]! = true ∧ cleared os[4]! = true
/-- [FG-RECOVERY/FC-RECOVERY/CK-FLUSH] Scenario: simultaneous flush and hit, reset, and allocation after release. -/
def goal_restart : Prop :=
  let os := (outputs (fill ++ [{response with io_flush := 1},idle,four 0,idle,rst,idle,four 1,idle])).drop fill.length
  os[0]!.io_refill = 1 ∧ cleared os[1]! = true ∧ os[3]!.io_ptw_req_0_valid = 1 ∧ cleared os[5]! = true ∧ os[7]!.io_ptw_req_0_valid = 1 ∧ os[7]!.io_ptw_req_0_bits_vpn = 14
end RTL2LeanGoals
