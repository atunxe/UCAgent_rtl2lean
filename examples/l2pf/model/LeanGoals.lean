import Verification
open Model
namespace PF
def cancel (i : Inputs) := (i.io_sfence_valid ||| i.io_csr_satp_changed ||| i.io_csr_vsatp_changed ||| i.io_csr_hgatp_changed ||| i.io_csr_priv_virt_changed) = 1
instance (i : Inputs) : Decidable (cancel i) := by unfold cancel; infer_instance
def group (i : Inputs) := (i.io_in_bits_vpn + 8).extractLsb' 3 35
def hit (s : State) (i : Inputs) (k : Nat) := s.regs.getLsbD (180+k) && (s.regs.extractLsb' (38+35*k) 35 == group i)
def fire (s : State) (i : Inputs) := s.regs.getLsbD 184 && i.io_out_ready.getLsbD 0
def slot (s : State) (i : Inputs) (k : Nat) :=
  (step s i).1.regs.extractLsb' (38+35*k) 35 =
    if i.reset = 0 ∧ fire s i ∧ s.regs.extractLsb' 178 2 = BitVec.ofNat 2 (3-k) then s.regs.extractLsb' 3 35 else s.regs.extractLsb' (38+35*k) 35
end PF
open PF
namespace RTL2LeanGoals
/-- [FG-L2PF/FC-BEHAVIOR/CK-CANDIDATE] Output is the pending register for every input. -/
def goal_payload : Prop := ∀ s i, (step s i).2.outputs.io_out_bits_req_info_vpn = s.regs.extractLsb' 0 38
/-- [FG-L2PF/FC-BEHAVIOR/CK-CANDIDATE] Sample on valid including wrap; otherwise retain. -/
def goal_candidate : Prop := ∀ s i, (step s i).1.regs.extractLsb' 0 38 = if i.io_in_valid = 1 then (i.io_in_bits_vpn + 8) &&& 274877906936 else s.regs.extractLsb' 0 38
/-- [FG-L2PF/FC-BEHAVIOR/CK-DEDUP] Only an unconsumed request or a fresh miss survives. -/
def goal_dedup : Prop := ∀ s i, (step s i).1.regs.extractLsb' 184 1 =
  if i.reset = 1 ∨ cancel i then 0 else if (s.regs.getLsbD 184 && !i.io_out_ready.getLsbD 0) || (i.io_in_valid.getLsbD 0 && !(hit s i 0 || hit s i 1 || hit s i 2 || hit s i 3)) then 1 else 0
/-- [FG-L2PF/FC-BEHAVIOR/CK-OUTPUT-HANDSHAKE] Pre-edge valid with asynchronous clear. -/
def goal_valid : Prop := ∀ s i, (step s i).2.outputs.io_out_valid = if i.reset = 1 then 0 else s.regs.extractLsb' 184 1
/-- [FG-L2PF/FC-BEHAVIOR/CK-OUTPUT-HANDSHAKE] Pointer rotates on ordinary acceptance. -/
def goal_pointer : Prop := ∀ s i, ¬cancel i → (step s i).1.regs.extractLsb' 178 2 = if i.reset = 1 then 0 else s.regs.extractLsb' 178 2 + (if fire s i then 1 else 0)
/-- [FG-L2PF/FC-BEHAVIOR/CK-OUTPUT-HANDSHAKE] The selected group is written; others remain. -/
def goal_slots : Prop := ∀ s i, ¬cancel i → slot s i 0 ∧ slot s i 1 ∧ slot s i 2 ∧ slot s i 3
/-- [FG-L2PF/FC-BEHAVIOR/CK-OUTPUT-HANDSHAKE] Valid history extends by one selected entry. -/
def goal_history : Prop := ∀ s i, (step s i).1.regs.extractLsb' 180 4 = if i.reset = 1 ∨ cancel i then 0 else s.regs.extractLsb' 180 4 ||| (if fire s i then (8#4 >>> (s.regs.extractLsb' 178 2)) else 0)
/-- [FG-L2PF/FC-BEHAVIOR/CK-S2XLATE] Independently gate each nonzero translation mode. -/
def goal_mode : Prop := ∀ s i, (step s i).2.outputs.io_out_bits_req_info_s2xlate = if i.io_csr_priv_virt = 0 then 0 else (if i.io_csr_vsatp_mode = 0 then 0 else 1) + (if i.io_csr_hgatp_mode = 0 then 0 else 2)
/-- [FG-L2PF/FC-RECOVERY/CK-FLUSH] All five validity flags cleared on any flush. -/
def goal_flush : Prop := ∀ s i, cancel i → (step s i).1.regs.extractLsb' 180 5 = 0
/-- [FG-L2PF/FC-RECOVERY/CK-RESET] Even without an edge reset clears pointer and all validity flags. -/
def goal_reset : Prop := ∀ s i, i.reset = 1 → (settle s i).1.regs.extractLsb' 178 7 = 0
end RTL2LeanGoals
