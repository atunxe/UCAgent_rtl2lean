import Verification
namespace Ring
def rd (s : Model.State) := s.regs.toNat / 2 % 64
def wr (s : Model.State) := s.regs.toNat / 128
def legal (s : Model.State) : Bool := rd s < 40 && wr s < 40
def count (s : Model.State) :=
  if rd s == wr s && s.regs.getLsbD 0 then 40 else (wr s + 40 - rd s) % 40
def enqueue (s : Model.State) (c : BitVec 8) : Bool := c.getLsbD 5 && count s < 40
def dequeue (s : Model.State) (c : BitVec 8) : Bool := c.getLsbD 6 && count s > 0
def store (s : Model.State) (c : BitVec 8) (p : BitVec 43) : Bool :=
  if legal s && c.toNat % 32 == 0 && c.toNat < 128 then
    let (t,f) := Model.step s ⟨c,p⟩
    (f.outputs.ready == 1) == decide (count s < 40) && legal t &&
      wr t == (wr s + (enqueue s c).toNat) % 40 &&
      count t == count s + (enqueue s c).toNat - (dequeue s c).toNat
  else true
def order (s : Model.State) (c : BitVec 8) (p : BitVec 43) : Bool :=
  if legal s && c.toNat % 32 == 0 && c.toNat < 128 then
    let (t,f) := Model.step s ⟨c,p⟩
    (f.outputs.valid == 1) == decide (count s > 0) && rd t == (rd s + (dequeue s c).toNat) % 40
  else true
def clear (s : Model.State) (c : BitVec 8) (p : BitVec 43) : Bool :=
  if c.toNat % 32 != 0 && c.toNat < 128 then
    let (t,f) := Model.step s ⟨c,p⟩
    t.regs == 0 && (!legal s || ((f.outputs.valid == 1) == decide (count s > 0) && (f.outputs.ready == 1) == decide (count s < 40)))
  else true
def reset (s : Model.State) (c : BitVec 8) (p : BitVec 43) : Bool :=
  if c.toNat >= 128 then
    let (t,f) := Model.step s ⟨c,p⟩
    t.regs == 0 && f.outputs.ready == 1 && f.outputs.valid == 0 && (Model.settle s ⟨c,p⟩).1.regs == 0
  else true
end Ring
namespace RTL2LeanGoals
/-- [FG-CORE/FC-BEHAVIOR/CK-ENQ-STORE] Write position, capacity and conservation on every normal transfer from legal positions. -/
def goal_store : Prop := ∀ s c p, Ring.store s c p = true
/-- [FG-CORE/FC-BEHAVIOR/CK-FIFO-ORDER] Head advances in cyclic order exactly on consumption in normal operation. -/
def goal_order : Prop := ∀ s c p, Ring.order s c p = true
/-- [FG-RECOVERY/FC-RECOVERY/CK-FLUSH] Any synchronous flush clears all occupancy and positions after pre-edge presentation. -/
def goal_clear : Prop := ∀ s c p, Ring.clear s c p = true
/-- [FG-RECOVERY/FC-RECOVERY/CK-RESET] Asynchronous reset clears positions and exposes empty and ready regardless of other controls. -/
def goal_reset : Prop := ∀ s c p, Ring.reset s c p = true
end RTL2LeanGoals
