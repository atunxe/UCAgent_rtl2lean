import Verification
set_option maxRecDepth 32000
set_option maxHeartbeats 0
open Model RTL2Lean
namespace Spec
def value {n : Nat} (x : BitVec n) := (List.range n).map x.getLsbD
def out (s : State) (i : Inputs) := (step s i).2.outputs
def nxt (s : State) (i : Inputs) := (step s i).1
def clear (s : State) := s.regs.getLsbD 309
def pulse (i : Inputs) := i.io_sfence_valid.getLsbD 0 || i.io_csr_satp_changed.getLsbD 0 || i.io_csr_vsatp_changed.getLsbD 0 || i.io_csr_hgatp_changed.getLsbD 0 || i.io_csr_priv_virt_changed.getLsbD 0
def empty (o : Outputs) := o.io_ptw_req_0_valid.getLsbD 0 = false ∧ o.io_tlb_resp_valid.getLsbD 0 = false ∧ o.io_tlb_req_0_ready.getLsbD 0 = true ∧ o.io_ptw_resp_ready.getLsbD 0 = true
def reqIn (i : Inputs) := value i.io_tlb_req_0_bits_s2xlate ++ value i.io_tlb_req_0_bits_vpn
def reqOut (o : Outputs) := value o.io_ptw_req_0_bits_s2xlate ++ value o.io_ptw_req_0_bits_vpn
def reqFire (s : State) (i : Inputs) := (out s i).io_tlb_req_0_ready.getLsbD 0 && i.io_tlb_req_0_valid.getLsbD 0
def respIn (i : Inputs) := value i.io_ptw_resp_bits_s1_addr_low ++ value i.io_ptw_resp_bits_s1_af ++ value i.io_ptw_resp_bits_s1_entry_asid ++ value i.io_ptw_resp_bits_s1_entry_level ++ value i.io_ptw_resp_bits_s1_entry_n ++ value i.io_ptw_resp_bits_s1_entry_pbmt ++ value i.io_ptw_resp_bits_s1_entry_perm_a ++ value i.io_ptw_resp_bits_s1_entry_perm_d ++ value i.io_ptw_resp_bits_s1_entry_perm_g ++ value i.io_ptw_resp_bits_s1_entry_perm_r ++ value i.io_ptw_resp_bits_s1_entry_perm_u ++ value i.io_ptw_resp_bits_s1_entry_perm_w ++ value i.io_ptw_resp_bits_s1_entry_perm_x ++ value i.io_ptw_resp_bits_s1_entry_ppn ++ value i.io_ptw_resp_bits_s1_entry_tag ++ value i.io_ptw_resp_bits_s1_entry_v ++ value i.io_ptw_resp_bits_s1_entry_vmid ++ value i.io_ptw_resp_bits_s1_pf ++ value i.io_ptw_resp_bits_s1_ppn_low_0 ++ value i.io_ptw_resp_bits_s1_ppn_low_1 ++ value i.io_ptw_resp_bits_s1_ppn_low_2 ++ value i.io_ptw_resp_bits_s1_ppn_low_3 ++ value i.io_ptw_resp_bits_s1_ppn_low_4 ++ value i.io_ptw_resp_bits_s1_ppn_low_5 ++ value i.io_ptw_resp_bits_s1_ppn_low_6 ++ value i.io_ptw_resp_bits_s1_ppn_low_7 ++ value i.io_ptw_resp_bits_s1_pteidx_0 ++ value i.io_ptw_resp_bits_s1_pteidx_1 ++ value i.io_ptw_resp_bits_s1_pteidx_2 ++ value i.io_ptw_resp_bits_s1_pteidx_3 ++ value i.io_ptw_resp_bits_s1_pteidx_4 ++ value i.io_ptw_resp_bits_s1_pteidx_5 ++ value i.io_ptw_resp_bits_s1_pteidx_6 ++ value i.io_ptw_resp_bits_s1_pteidx_7 ++ value i.io_ptw_resp_bits_s1_valididx_0 ++ value i.io_ptw_resp_bits_s1_valididx_1 ++ value i.io_ptw_resp_bits_s1_valididx_2 ++ value i.io_ptw_resp_bits_s1_valididx_3 ++ value i.io_ptw_resp_bits_s1_valididx_4 ++ value i.io_ptw_resp_bits_s1_valididx_5 ++ value i.io_ptw_resp_bits_s1_valididx_6 ++ value i.io_ptw_resp_bits_s1_valididx_7 ++ value i.io_ptw_resp_bits_s2_entry_level ++ value i.io_ptw_resp_bits_s2_entry_n ++ value i.io_ptw_resp_bits_s2_entry_pbmt ++ value i.io_ptw_resp_bits_s2_entry_perm_a ++ value i.io_ptw_resp_bits_s2_entry_perm_d ++ value i.io_ptw_resp_bits_s2_entry_perm_r ++ value i.io_ptw_resp_bits_s2_entry_perm_w ++ value i.io_ptw_resp_bits_s2_entry_perm_x ++ value i.io_ptw_resp_bits_s2_entry_ppn ++ value i.io_ptw_resp_bits_s2_entry_tag ++ value i.io_ptw_resp_bits_s2_entry_vmid ++ value i.io_ptw_resp_bits_s2_gaf ++ value i.io_ptw_resp_bits_s2_gpf ++ value i.io_ptw_resp_bits_s2xlate
def respOut (o : Outputs) := value o.io_tlb_resp_bits_s1_addr_low ++ value o.io_tlb_resp_bits_s1_af ++ value o.io_tlb_resp_bits_s1_entry_asid ++ value o.io_tlb_resp_bits_s1_entry_level ++ value o.io_tlb_resp_bits_s1_entry_n ++ value o.io_tlb_resp_bits_s1_entry_pbmt ++ value o.io_tlb_resp_bits_s1_entry_perm_a ++ value o.io_tlb_resp_bits_s1_entry_perm_d ++ value o.io_tlb_resp_bits_s1_entry_perm_g ++ value o.io_tlb_resp_bits_s1_entry_perm_r ++ value o.io_tlb_resp_bits_s1_entry_perm_u ++ value o.io_tlb_resp_bits_s1_entry_perm_w ++ value o.io_tlb_resp_bits_s1_entry_perm_x ++ value o.io_tlb_resp_bits_s1_entry_ppn ++ value o.io_tlb_resp_bits_s1_entry_tag ++ value o.io_tlb_resp_bits_s1_entry_v ++ value o.io_tlb_resp_bits_s1_entry_vmid ++ value o.io_tlb_resp_bits_s1_pf ++ value o.io_tlb_resp_bits_s1_ppn_low_0 ++ value o.io_tlb_resp_bits_s1_ppn_low_1 ++ value o.io_tlb_resp_bits_s1_ppn_low_2 ++ value o.io_tlb_resp_bits_s1_ppn_low_3 ++ value o.io_tlb_resp_bits_s1_ppn_low_4 ++ value o.io_tlb_resp_bits_s1_ppn_low_5 ++ value o.io_tlb_resp_bits_s1_ppn_low_6 ++ value o.io_tlb_resp_bits_s1_ppn_low_7 ++ value o.io_tlb_resp_bits_s1_pteidx_0 ++ value o.io_tlb_resp_bits_s1_pteidx_1 ++ value o.io_tlb_resp_bits_s1_pteidx_2 ++ value o.io_tlb_resp_bits_s1_pteidx_3 ++ value o.io_tlb_resp_bits_s1_pteidx_4 ++ value o.io_tlb_resp_bits_s1_pteidx_5 ++ value o.io_tlb_resp_bits_s1_pteidx_6 ++ value o.io_tlb_resp_bits_s1_pteidx_7 ++ value o.io_tlb_resp_bits_s1_valididx_0 ++ value o.io_tlb_resp_bits_s1_valididx_1 ++ value o.io_tlb_resp_bits_s1_valididx_2 ++ value o.io_tlb_resp_bits_s1_valididx_3 ++ value o.io_tlb_resp_bits_s1_valididx_4 ++ value o.io_tlb_resp_bits_s1_valididx_5 ++ value o.io_tlb_resp_bits_s1_valididx_6 ++ value o.io_tlb_resp_bits_s1_valididx_7 ++ value o.io_tlb_resp_bits_s2_entry_level ++ value o.io_tlb_resp_bits_s2_entry_n ++ value o.io_tlb_resp_bits_s2_entry_pbmt ++ value o.io_tlb_resp_bits_s2_entry_perm_a ++ value o.io_tlb_resp_bits_s2_entry_perm_d ++ value o.io_tlb_resp_bits_s2_entry_perm_r ++ value o.io_tlb_resp_bits_s2_entry_perm_w ++ value o.io_tlb_resp_bits_s2_entry_perm_x ++ value o.io_tlb_resp_bits_s2_entry_ppn ++ value o.io_tlb_resp_bits_s2_entry_tag ++ value o.io_tlb_resp_bits_s2_entry_vmid ++ value o.io_tlb_resp_bits_s2_gaf ++ value o.io_tlb_resp_bits_s2_gpf ++ value o.io_tlb_resp_bits_s2xlate
def respFire (s : State) (i : Inputs) := (out s i).io_ptw_resp_ready.getLsbD 0 && i.io_ptw_resp_valid.getLsbD 0
end Spec
open Spec
namespace RTL2LeanGoals
/-- [FG-CORE/FC-REQ-FORWARD/CK-REQ-ACCEPT] 入口接受后下一周期目标 valid 与载荷正确，接受后释放 -/
def goal_req_accept : Prop := ∀ (s : State) (i j : Inputs), i.reset.getLsbD 0 = false → j.reset.getLsbD 0 = false →
  (reqFire s i = true → clear s = false → (out (nxt s i) j).io_ptw_req_0_valid.getLsbD 0 = true ∧ reqOut (out (nxt s i) j) = reqIn i) ∧
  ((out s i).io_ptw_req_0_valid.getLsbD 0 = true → i.io_ptw_req_0_ready.getLsbD 0 = true → (out (nxt s i) j).io_tlb_req_0_ready.getLsbD 0 = true)

/-- [FG-CORE/FC-REQ-FORWARD/CK-REQ-BACKPRESSURE] 占用期间 ready 为 0 且 valid/载荷保持 -/
def goal_req_hold : Prop := ∀ (s : State) (i j : Inputs), (out s i).io_ptw_req_0_valid.getLsbD 0 = true →
  (out s i).io_tlb_req_0_ready.getLsbD 0 = false ∧ (i.io_ptw_req_0_ready.getLsbD 0 = false → clear s = false → j.reset.getLsbD 0 = false →
  (out (nxt s i) j).io_ptw_req_0_valid.getLsbD 0 = true ∧ reqOut (out (nxt s i) j) = reqOut (out s i))

/-- [FG-CORE/FC-RESP-FORWARD/CK-RESP-ACCEPT] 响应进入后下一周期 TLB valid 与全字段正确，消费后释放 -/
def goal_resp_accept : Prop := ∀ (s : State) (i j : Inputs), i.reset.getLsbD 0 = false → j.reset.getLsbD 0 = false →
  (respFire s i = true → clear s = false → (out (nxt s i) j).io_tlb_resp_valid.getLsbD 0 = true ∧ respOut (out (nxt s i) j) = respIn i) ∧
  ((out s i).io_tlb_resp_valid.getLsbD 0 = true → i.io_tlb_resp_ready.getLsbD 0 = true → (out (nxt s i) j).io_ptw_resp_ready.getLsbD 0 = true)

/-- [FG-CORE/FC-RESP-FORWARD/CK-RESP-BACKPRESSURE] 缓冲占用期间 ready 为 0 且载荷保持 -/
def goal_resp_hold : Prop := ∀ (s : State) (i j : Inputs), (out s i).io_tlb_resp_valid.getLsbD 0 = true →
  (out s i).io_ptw_resp_ready.getLsbD 0 = false ∧ (i.io_tlb_resp_ready.getLsbD 0 = false → clear s = false → j.reset.getLsbD 0 = false →
  (out (nxt s i) j).io_tlb_resp_valid.getLsbD 0 = true ∧ respOut (out (nxt s i) j) = respOut (out s i))

/-- [FG-RECOVERY/FC-RECOVERY/CK-RESET] 复位立即 ready=1、valid=0，释放后恢复空闲 -/
def goal_reset : Prop := ∀ (s : State) (i j : Inputs), i.reset.getLsbD 0 = true → empty (settle s i).2 ∧ empty (out (settle s i).1 j) ∧ empty (out (nxt s i) j)

/-- [FG-RECOVERY/FC-RECOVERY/CK-FLUSH] 维护源有效后约 3 周期清除占用，已完成事务不回滚 -/
def goal_flush : Prop := ∀ (s : State) (a b c d : Inputs), clear (nxt (nxt s a) b) = pulse a ∧ (pulse a = true → empty (out (nxt (nxt (nxt s a) b) c) d))

/-- [FG-RECOVERY/FC-RECOVERY/CK-FLUSH-RACE] 同拍竞争时清零优先于未完成保持，已握手事务保留 -/
def goal_race : Prop := ∀ (s : State) (i j : Inputs), clear s = true → empty (out (nxt s i) j) ∧ (i.reset.getLsbD 0 = false → (out s i).io_ptw_req_0_valid.getLsbD 0 = s.regs.getLsbD 310 ∧ (out s i).io_tlb_resp_valid.getLsbD 0 = s.regs.getLsbD 311)

end RTL2LeanGoals
