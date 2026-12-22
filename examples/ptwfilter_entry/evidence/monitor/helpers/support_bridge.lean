import Verification

open Model RTL2Lean
namespace RTL2LeanRegisterBridge
set_option maxRecDepth 32768
set_option maxHeartbeats 400000

private def modelName (n : String) : Lean.Name :=
  .str (.str (.num (.str (.mkSimple "_private") "EntryCheck") 0) "Model") n

open Lean Elab Term in
elab "bridgeModelFn%" n:str : term => return mkConst (modelName n.getString)

open Lean Elab Tactic in
elab "bridgeExpandEval" : tactic => liftMetaTactic1 fun g => do
  g.deltaTarget fun n => n == modelName "evaluate"

abbrev wires := bridgeModelFn% "evalWires"

private theorem packBit (bs : List Bool) (i : Nat) : (pack bs).testBit i = bs.getD i false := by
  induction bs generalizing i with
  | nil => simp [pack, List.getD]
  | cons x xs ih =>
    change (pack xs * 2 + (if x then 1 else 0)).testBit i = _
    cases i with
    | zero => cases x <;> simp [Nat.testBit_zero, List.getD, Nat.add_mod]
    | succ i =>
      rw [Nat.testBit_succ, show (pack xs * 2 + (if x then 1 else 0)) / 2 = pack xs by split <;> omega, ih]
      rfl


private theorem low (bs : List Bool) (cs : List (List Bool)) (i : Nat) (h : i < bs.length) :
    (packChunks (bs :: cs)).testBit i = bs.getD i false := by
  change ((packChunks cs <<< bs.length) ||| pack bs).testBit i = _
  simp [Nat.testBit_shiftLeft, show ¬ bs.length ≤ i by omega, packBit]

private theorem high (bs : List Bool) (cs : List (List Bool)) (i : Nat) (h : bs.length ≤ i) :
    (packChunks (bs :: cs)).testBit i = (packChunks cs).testBit (i - bs.length) := by
  change ((packChunks cs <<< bs.length) ||| pack bs).testBit i = _
  simp [Nat.testBit_shiftLeft, h, packBit, List.getD, List.getElem?_eq_none h]

abbrev block0 := bridgeModelFn% "packChunk_0"
private theorem size0 (w : Array Bool) : (block0 w).length = 256 := by rfl

abbrev block1 := bridgeModelFn% "packChunk_1"
private theorem size1 (w : Array Bool) : (block1 w).length = 256 := by rfl

abbrev block2 := bridgeModelFn% "packChunk_2"
private theorem size2 (w : Array Bool) : (block2 w).length = 240 := by rfl

private theorem nextPacked (s : State) (u : Inputs) :
    (step s u).1.regs = BitVec.ofNat 752 (packChunks [block0 (wires s u), block1 (wires s u), block2 (wires s u)]) := by
  with_unfolding_all rfl

private theorem skip_15 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) :
    (packChunks [c0, c1, c2]).testBit 15 = c0.getD 15 false := by
  exact low _ _ _ (by rw [h0]; decide)

private theorem read_15 (w : Array Bool) :
    (block0 w).getD 15 false = true := by rfl

private theorem packed_15 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 15 = true :=
  (skip_15 (block0 w) (block1 w) (block2 w) (size0 w)).trans (read_15 w)

def current_15 (s : State) : Bool := s.regs.getLsbD 15
theorem next_15 (s : State) (u : Inputs) :
    current_15 (step s u).1 = true := by
  unfold current_15
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 15 < 752), Bool.true_and]
  exact packed_15 (wires s u)

private theorem skip_16 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) :
    (packChunks [c0, c1, c2]).testBit 16 = c0.getD 16 false := by
  exact low _ _ _ (by rw [h0]; decide)

private theorem read_16 (w : Array Bool) :
    (block0 w).getD 16 false = w[9515]! := by rfl

private theorem packed_16 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 16 = w[9515]! :=
  (skip_16 (block0 w) (block1 w) (block2 w) (size0 w)).trans (read_16 w)

def current_16 (s : State) : Bool := s.regs.getLsbD 16
theorem next_16 (s : State) (u : Inputs) :
    current_16 (step s u).1 = (wires s u)[9515]! := by
  unfold current_16
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 16 < 752), Bool.true_and]
  exact packed_16 (wires s u)

private theorem skip_18 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) :
    (packChunks [c0, c1, c2]).testBit 18 = c0.getD 18 false := by
  exact low _ _ _ (by rw [h0]; decide)

private theorem read_18 (w : Array Bool) :
    (block0 w).getD 18 false = w[13086]! := by rfl

private theorem packed_18 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 18 = w[13086]! :=
  (skip_18 (block0 w) (block1 w) (block2 w) (size0 w)).trans (read_18 w)

def current_18 (s : State) : Bool := s.regs.getLsbD 18
theorem next_18 (s : State) (u : Inputs) :
    current_18 (step s u).1 = (wires s u)[13086]! := by
  unfold current_18
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 18 < 752), Bool.true_and]
  exact packed_18 (wires s u)

private theorem skip_19 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) :
    (packChunks [c0, c1, c2]).testBit 19 = c0.getD 19 false := by
  exact low _ _ _ (by rw [h0]; decide)

private theorem read_19 (w : Array Bool) :
    (block0 w).getD 19 false = w[11577]! := by rfl

private theorem packed_19 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 19 = w[11577]! :=
  (skip_19 (block0 w) (block1 w) (block2 w) (size0 w)).trans (read_19 w)

def current_19 (s : State) : Bool := s.regs.getLsbD 19
theorem next_19 (s : State) (u : Inputs) :
    current_19 (step s u).1 = (wires s u)[11577]! := by
  unfold current_19
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 19 < 752), Bool.true_and]
  exact packed_19 (wires s u)

private theorem skip_703 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) (h1 : c1.length = 256) (h2 : c2.length = 240) :
    (packChunks [c0, c1, c2]).testBit 703 = c2.getD 191 false := by
  rw [high _ _ _ (by rw [h0]; decide), h0]
  change (packChunks [c1, c2]).testBit 447 = _
  rw [high _ _ _ (by rw [h1]; decide), h1]
  change (packChunks [c2]).testBit 191 = _
  exact low _ _ _ (by rw [h2]; decide)

private theorem read_703 (w : Array Bool) :
    (block2 w).getD 191 false = w[9290]! := by rfl

private theorem packed_703 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 703 = w[9290]! :=
  (skip_703 (block0 w) (block1 w) (block2 w) (size0 w) (size1 w) (size2 w)).trans (read_703 w)

def current_703 (s : State) : Bool := s.regs.getLsbD 703
theorem next_703 (s : State) (u : Inputs) :
    current_703 (step s u).1 = (wires s u)[9290]! := by
  unfold current_703
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 703 < 752), Bool.true_and]
  exact packed_703 (wires s u)

private theorem skip_736 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) (h1 : c1.length = 256) (h2 : c2.length = 240) :
    (packChunks [c0, c1, c2]).testBit 736 = c2.getD 224 false := by
  rw [high _ _ _ (by rw [h0]; decide), h0]
  change (packChunks [c1, c2]).testBit 480 = _
  rw [high _ _ _ (by rw [h1]; decide), h1]
  change (packChunks [c2]).testBit 224 = _
  exact low _ _ _ (by rw [h2]; decide)

private theorem read_736 (w : Array Bool) :
    (block2 w).getD 224 false = w[20255]! := by rfl

private theorem packed_736 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 736 = w[20255]! :=
  (skip_736 (block0 w) (block1 w) (block2 w) (size0 w) (size1 w) (size2 w)).trans (read_736 w)

def current_736 (s : State) : Bool := s.regs.getLsbD 736
theorem next_736 (s : State) (u : Inputs) :
    current_736 (step s u).1 = (wires s u)[20255]! := by
  unfold current_736
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 736 < 752), Bool.true_and]
  exact packed_736 (wires s u)

private theorem skip_737 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) (h1 : c1.length = 256) (h2 : c2.length = 240) :
    (packChunks [c0, c1, c2]).testBit 737 = c2.getD 225 false := by
  rw [high _ _ _ (by rw [h0]; decide), h0]
  change (packChunks [c1, c2]).testBit 481 = _
  rw [high _ _ _ (by rw [h1]; decide), h1]
  change (packChunks [c2]).testBit 225 = _
  exact low _ _ _ (by rw [h2]; decide)

private theorem read_737 (w : Array Bool) :
    (block2 w).getD 225 false = w[20315]! := by rfl

private theorem packed_737 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 737 = w[20315]! :=
  (skip_737 (block0 w) (block1 w) (block2 w) (size0 w) (size1 w) (size2 w)).trans (read_737 w)

def current_737 (s : State) : Bool := s.regs.getLsbD 737
theorem next_737 (s : State) (u : Inputs) :
    current_737 (step s u).1 = (wires s u)[20315]! := by
  unfold current_737
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 737 < 752), Bool.true_and]
  exact packed_737 (wires s u)

private theorem skip_738 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) (h1 : c1.length = 256) (h2 : c2.length = 240) :
    (packChunks [c0, c1, c2]).testBit 738 = c2.getD 226 false := by
  rw [high _ _ _ (by rw [h0]; decide), h0]
  change (packChunks [c1, c2]).testBit 482 = _
  rw [high _ _ _ (by rw [h1]; decide), h1]
  change (packChunks [c2]).testBit 226 = _
  exact low _ _ _ (by rw [h2]; decide)

private theorem read_738 (w : Array Bool) :
    (block2 w).getD 226 false = w[20317]! := by rfl

private theorem packed_738 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 738 = w[20317]! :=
  (skip_738 (block0 w) (block1 w) (block2 w) (size0 w) (size1 w) (size2 w)).trans (read_738 w)

def current_738 (s : State) : Bool := s.regs.getLsbD 738
theorem next_738 (s : State) (u : Inputs) :
    current_738 (step s u).1 = (wires s u)[20317]! := by
  unfold current_738
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 738 < 752), Bool.true_and]
  exact packed_738 (wires s u)

private theorem skip_739 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) (h1 : c1.length = 256) (h2 : c2.length = 240) :
    (packChunks [c0, c1, c2]).testBit 739 = c2.getD 227 false := by
  rw [high _ _ _ (by rw [h0]; decide), h0]
  change (packChunks [c1, c2]).testBit 483 = _
  rw [high _ _ _ (by rw [h1]; decide), h1]
  change (packChunks [c2]).testBit 227 = _
  exact low _ _ _ (by rw [h2]; decide)

private theorem read_739 (w : Array Bool) :
    (block2 w).getD 227 false = w[20319]! := by rfl

private theorem packed_739 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 739 = w[20319]! :=
  (skip_739 (block0 w) (block1 w) (block2 w) (size0 w) (size1 w) (size2 w)).trans (read_739 w)

def current_739 (s : State) : Bool := s.regs.getLsbD 739
theorem next_739 (s : State) (u : Inputs) :
    current_739 (step s u).1 = (wires s u)[20319]! := by
  unfold current_739
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 739 < 752), Bool.true_and]
  exact packed_739 (wires s u)

private theorem skip_740 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) (h1 : c1.length = 256) (h2 : c2.length = 240) :
    (packChunks [c0, c1, c2]).testBit 740 = c2.getD 228 false := by
  rw [high _ _ _ (by rw [h0]; decide), h0]
  change (packChunks [c1, c2]).testBit 484 = _
  rw [high _ _ _ (by rw [h1]; decide), h1]
  change (packChunks [c2]).testBit 228 = _
  exact low _ _ _ (by rw [h2]; decide)

private theorem read_740 (w : Array Bool) :
    (block2 w).getD 228 false = w[20321]! := by rfl

private theorem packed_740 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 740 = w[20321]! :=
  (skip_740 (block0 w) (block1 w) (block2 w) (size0 w) (size1 w) (size2 w)).trans (read_740 w)

def current_740 (s : State) : Bool := s.regs.getLsbD 740
theorem next_740 (s : State) (u : Inputs) :
    current_740 (step s u).1 = (wires s u)[20321]! := by
  unfold current_740
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 740 < 752), Bool.true_and]
  exact packed_740 (wires s u)

private theorem skip_741 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) (h1 : c1.length = 256) (h2 : c2.length = 240) :
    (packChunks [c0, c1, c2]).testBit 741 = c2.getD 229 false := by
  rw [high _ _ _ (by rw [h0]; decide), h0]
  change (packChunks [c1, c2]).testBit 485 = _
  rw [high _ _ _ (by rw [h1]; decide), h1]
  change (packChunks [c2]).testBit 229 = _
  exact low _ _ _ (by rw [h2]; decide)

private theorem read_741 (w : Array Bool) :
    (block2 w).getD 229 false = w[20323]! := by rfl

private theorem packed_741 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 741 = w[20323]! :=
  (skip_741 (block0 w) (block1 w) (block2 w) (size0 w) (size1 w) (size2 w)).trans (read_741 w)

def current_741 (s : State) : Bool := s.regs.getLsbD 741
theorem next_741 (s : State) (u : Inputs) :
    current_741 (step s u).1 = (wires s u)[20323]! := by
  unfold current_741
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 741 < 752), Bool.true_and]
  exact packed_741 (wires s u)

private theorem skip_742 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) (h1 : c1.length = 256) (h2 : c2.length = 240) :
    (packChunks [c0, c1, c2]).testBit 742 = c2.getD 230 false := by
  rw [high _ _ _ (by rw [h0]; decide), h0]
  change (packChunks [c1, c2]).testBit 486 = _
  rw [high _ _ _ (by rw [h1]; decide), h1]
  change (packChunks [c2]).testBit 230 = _
  exact low _ _ _ (by rw [h2]; decide)

private theorem read_742 (w : Array Bool) :
    (block2 w).getD 230 false = w[20325]! := by rfl

private theorem packed_742 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 742 = w[20325]! :=
  (skip_742 (block0 w) (block1 w) (block2 w) (size0 w) (size1 w) (size2 w)).trans (read_742 w)

def current_742 (s : State) : Bool := s.regs.getLsbD 742
theorem next_742 (s : State) (u : Inputs) :
    current_742 (step s u).1 = (wires s u)[20325]! := by
  unfold current_742
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 742 < 752), Bool.true_and]
  exact packed_742 (wires s u)

private theorem skip_743 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) (h1 : c1.length = 256) (h2 : c2.length = 240) :
    (packChunks [c0, c1, c2]).testBit 743 = c2.getD 231 false := by
  rw [high _ _ _ (by rw [h0]; decide), h0]
  change (packChunks [c1, c2]).testBit 487 = _
  rw [high _ _ _ (by rw [h1]; decide), h1]
  change (packChunks [c2]).testBit 231 = _
  exact low _ _ _ (by rw [h2]; decide)

private theorem read_743 (w : Array Bool) :
    (block2 w).getD 231 false = w[20327]! := by rfl

private theorem packed_743 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 743 = w[20327]! :=
  (skip_743 (block0 w) (block1 w) (block2 w) (size0 w) (size1 w) (size2 w)).trans (read_743 w)

def current_743 (s : State) : Bool := s.regs.getLsbD 743
theorem next_743 (s : State) (u : Inputs) :
    current_743 (step s u).1 = (wires s u)[20327]! := by
  unfold current_743
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 743 < 752), Bool.true_and]
  exact packed_743 (wires s u)

private theorem skip_744 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) (h1 : c1.length = 256) (h2 : c2.length = 240) :
    (packChunks [c0, c1, c2]).testBit 744 = c2.getD 232 false := by
  rw [high _ _ _ (by rw [h0]; decide), h0]
  change (packChunks [c1, c2]).testBit 488 = _
  rw [high _ _ _ (by rw [h1]; decide), h1]
  change (packChunks [c2]).testBit 232 = _
  exact low _ _ _ (by rw [h2]; decide)

private theorem read_744 (w : Array Bool) :
    (block2 w).getD 232 false = w[20307]! := by rfl

private theorem packed_744 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 744 = w[20307]! :=
  (skip_744 (block0 w) (block1 w) (block2 w) (size0 w) (size1 w) (size2 w)).trans (read_744 w)

def current_744 (s : State) : Bool := s.regs.getLsbD 744
theorem next_744 (s : State) (u : Inputs) :
    current_744 (step s u).1 = (wires s u)[20307]! := by
  unfold current_744
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 744 < 752), Bool.true_and]
  exact packed_744 (wires s u)

private theorem skip_745 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) (h1 : c1.length = 256) (h2 : c2.length = 240) :
    (packChunks [c0, c1, c2]).testBit 745 = c2.getD 233 false := by
  rw [high _ _ _ (by rw [h0]; decide), h0]
  change (packChunks [c1, c2]).testBit 489 = _
  rw [high _ _ _ (by rw [h1]; decide), h1]
  change (packChunks [c2]).testBit 233 = _
  exact low _ _ _ (by rw [h2]; decide)

private theorem read_745 (w : Array Bool) :
    (block2 w).getD 233 false = w[20309]! := by rfl

private theorem packed_745 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 745 = w[20309]! :=
  (skip_745 (block0 w) (block1 w) (block2 w) (size0 w) (size1 w) (size2 w)).trans (read_745 w)

def current_745 (s : State) : Bool := s.regs.getLsbD 745
theorem next_745 (s : State) (u : Inputs) :
    current_745 (step s u).1 = (wires s u)[20309]! := by
  unfold current_745
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 745 < 752), Bool.true_and]
  exact packed_745 (wires s u)

private theorem skip_746 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) (h1 : c1.length = 256) (h2 : c2.length = 240) :
    (packChunks [c0, c1, c2]).testBit 746 = c2.getD 234 false := by
  rw [high _ _ _ (by rw [h0]; decide), h0]
  change (packChunks [c1, c2]).testBit 490 = _
  rw [high _ _ _ (by rw [h1]; decide), h1]
  change (packChunks [c2]).testBit 234 = _
  exact low _ _ _ (by rw [h2]; decide)

private theorem read_746 (w : Array Bool) :
    (block2 w).getD 234 false = w[20311]! := by rfl

private theorem packed_746 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 746 = w[20311]! :=
  (skip_746 (block0 w) (block1 w) (block2 w) (size0 w) (size1 w) (size2 w)).trans (read_746 w)

def current_746 (s : State) : Bool := s.regs.getLsbD 746
theorem next_746 (s : State) (u : Inputs) :
    current_746 (step s u).1 = (wires s u)[20311]! := by
  unfold current_746
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 746 < 752), Bool.true_and]
  exact packed_746 (wires s u)

private theorem skip_747 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) (h1 : c1.length = 256) (h2 : c2.length = 240) :
    (packChunks [c0, c1, c2]).testBit 747 = c2.getD 235 false := by
  rw [high _ _ _ (by rw [h0]; decide), h0]
  change (packChunks [c1, c2]).testBit 491 = _
  rw [high _ _ _ (by rw [h1]; decide), h1]
  change (packChunks [c2]).testBit 235 = _
  exact low _ _ _ (by rw [h2]; decide)

private theorem read_747 (w : Array Bool) :
    (block2 w).getD 235 false = w[20313]! := by rfl

private theorem packed_747 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 747 = w[20313]! :=
  (skip_747 (block0 w) (block1 w) (block2 w) (size0 w) (size1 w) (size2 w)).trans (read_747 w)

def current_747 (s : State) : Bool := s.regs.getLsbD 747
theorem next_747 (s : State) (u : Inputs) :
    current_747 (step s u).1 = (wires s u)[20313]! := by
  unfold current_747
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 747 < 752), Bool.true_and]
  exact packed_747 (wires s u)

private theorem skip_748 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) (h1 : c1.length = 256) (h2 : c2.length = 240) :
    (packChunks [c0, c1, c2]).testBit 748 = c2.getD 236 false := by
  rw [high _ _ _ (by rw [h0]; decide), h0]
  change (packChunks [c1, c2]).testBit 492 = _
  rw [high _ _ _ (by rw [h1]; decide), h1]
  change (packChunks [c2]).testBit 236 = _
  exact low _ _ _ (by rw [h2]; decide)

private theorem read_748 (w : Array Bool) :
    (block2 w).getD 236 false = w[20305]! := by rfl

private theorem packed_748 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 748 = w[20305]! :=
  (skip_748 (block0 w) (block1 w) (block2 w) (size0 w) (size1 w) (size2 w)).trans (read_748 w)

def current_748 (s : State) : Bool := s.regs.getLsbD 748
theorem next_748 (s : State) (u : Inputs) :
    current_748 (step s u).1 = (wires s u)[20305]! := by
  unfold current_748
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 748 < 752), Bool.true_and]
  exact packed_748 (wires s u)

private theorem skip_749 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) (h1 : c1.length = 256) (h2 : c2.length = 240) :
    (packChunks [c0, c1, c2]).testBit 749 = c2.getD 237 false := by
  rw [high _ _ _ (by rw [h0]; decide), h0]
  change (packChunks [c1, c2]).testBit 493 = _
  rw [high _ _ _ (by rw [h1]; decide), h1]
  change (packChunks [c2]).testBit 237 = _
  exact low _ _ _ (by rw [h2]; decide)

private theorem read_749 (w : Array Bool) :
    (block2 w).getD 237 false = w[20303]! := by rfl

private theorem packed_749 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 749 = w[20303]! :=
  (skip_749 (block0 w) (block1 w) (block2 w) (size0 w) (size1 w) (size2 w)).trans (read_749 w)

def current_749 (s : State) : Bool := s.regs.getLsbD 749
theorem next_749 (s : State) (u : Inputs) :
    current_749 (step s u).1 = (wires s u)[20303]! := by
  unfold current_749
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 749 < 752), Bool.true_and]
  exact packed_749 (wires s u)

private theorem skip_750 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) (h1 : c1.length = 256) (h2 : c2.length = 240) :
    (packChunks [c0, c1, c2]).testBit 750 = c2.getD 238 false := by
  rw [high _ _ _ (by rw [h0]; decide), h0]
  change (packChunks [c1, c2]).testBit 494 = _
  rw [high _ _ _ (by rw [h1]; decide), h1]
  change (packChunks [c2]).testBit 238 = _
  exact low _ _ _ (by rw [h2]; decide)

private theorem read_750 (w : Array Bool) :
    (block2 w).getD 238 false = w[20301]! := by rfl

private theorem packed_750 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 750 = w[20301]! :=
  (skip_750 (block0 w) (block1 w) (block2 w) (size0 w) (size1 w) (size2 w)).trans (read_750 w)

def current_750 (s : State) : Bool := s.regs.getLsbD 750
theorem next_750 (s : State) (u : Inputs) :
    current_750 (step s u).1 = (wires s u)[20301]! := by
  unfold current_750
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 750 < 752), Bool.true_and]
  exact packed_750 (wires s u)

private theorem skip_751 (c0 c1 c2 : List Bool) (h0 : c0.length = 256) (h1 : c1.length = 256) (h2 : c2.length = 240) :
    (packChunks [c0, c1, c2]).testBit 751 = c2.getD 239 false := by
  rw [high _ _ _ (by rw [h0]; decide), h0]
  change (packChunks [c1, c2]).testBit 495 = _
  rw [high _ _ _ (by rw [h1]; decide), h1]
  change (packChunks [c2]).testBit 239 = _
  exact low _ _ _ (by rw [h2]; decide)

private theorem read_751 (w : Array Bool) :
    (block2 w).getD 239 false = w[20293]! := by rfl

private theorem packed_751 (w : Array Bool) :
    (packChunks [block0 w, block1 w, block2 w]).testBit 751 = w[20293]! :=
  (skip_751 (block0 w) (block1 w) (block2 w) (size0 w) (size1 w) (size2 w)).trans (read_751 w)

def current_751 (s : State) : Bool := s.regs.getLsbD 751
theorem next_751 (s : State) (u : Inputs) :
    current_751 (step s u).1 = (wires s u)[20293]! := by
  unfold current_751
  rw [nextPacked, BitVec.getLsbD_ofNat, decide_eq_true (by decide : 751 < 752), Bool.true_and]
  exact packed_751 (wires s u)

end RTL2LeanRegisterBridge
