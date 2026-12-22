import Verification
open Model
namespace B
def cfg (s : State) := s.regs.extractLsb' 7 6
def enabled (s : State) := s.regs.getLsbD 6
def lock (s : State) := s.regs.getLsbD 12
def norm (d : BitVec 6) : BitVec 6 :=
  let a := if d &&& 24 == 16 then d ||| 8 else d
  if d &&& 1 == 0 then a &&& 61 else a
def visible (o : Outputs) := o.io_pmp_0_cfg_l ++ o.io_pmp_0_cfg_a ++ o.io_pmp_0_cfg_x ++ o.io_pmp_0_cfg_w ++ o.io_pmp_0_cfg_r
end B
open B
namespace RTL2LeanGoals
/-- [FG-API/FC-CSR-CONTRACT/CK-CSR-CAPTURE] Entry zero: capture CSR strobe and payload. -/
def goal_capture : Prop := ∀ (s : State) (x : Inputs),
  enabled (step s x).1 = (x.reset == 0 && x.io_distribute_csr_w_valid == 1 && x.io_distribute_csr_w_bits_addr == 0x3a0) ∧
  (x.io_distribute_csr_w_valid = 1 → (step s x).1.regs.extractLsb' 0 6 =
    (x.io_distribute_csr_w_bits_data.extractLsb' 7 1 ++ x.io_distribute_csr_w_bits_data.extractLsb' 0 5))
/-- [FG-CORE/FC-PMP-CONFIG/CK-PMP-CFG] Entry zero: commit normalized configuration. -/
def goal_normal : Prop := ∀ (s : State) (x : Inputs), x.reset = 0 → enabled s = true → lock s = false →
  cfg (step s x).1 = norm (s.regs.extractLsb' 0 6)
/-- [FG-API/FC-CSR-CONTRACT/CK-NO-EFFECT] Entry zero: no pending selection holds. -/
def goal_hold : Prop := ∀ (s : State) (x : Inputs), x.reset = 0 → enabled s = false → cfg (step s x).1 = cfg s
/-- [FG-LOCK/FC-LOCK-IMMUTABILITY/CK-PMP-LOCK] Entry zero: lock persists with all permissions. -/
def goal_lock : Prop := ∀ (s : State) (x : Inputs), x.reset = 0 → lock s = true → cfg (step s x).1 = cfg s
/-- [FG-RECOVERY/FC-RESET-RECOVERY/CK-RESET] Entry zero: reset cancels and clears even without an edge. -/
def goal_clear : Prop := ∀ (s : State) (x : Inputs), x.reset = 1 →
  (step s x).1.regs.extractLsb' 6 7 = 0 ∧ (settle s x).1.regs.extractLsb' 6 7 = 0
/-- [FG-API/FC-OUTPUT-MAP/CK-OUTPUT-MAP] Entry zero: all visible configuration bits. -/
def goal_view : Prop := ∀ (s : State) (x : Inputs), visible (step s x).2.outputs = if x.reset == 1 then 0 else cfg s
end RTL2LeanGoals
