import Std

namespace RTL2Lean

/-- A single write port, observed after its active edge. -/
def writeRow {Addr Data : Type} [DecidableEq Addr] (mem : Addr → Data)
    (addr : Addr) (data : Data) (enable : Bool) (query : Addr) : Data :=
  if enable && decide (query = addr) then data else mem query

theorem writeRow_same {Addr Data : Type} [DecidableEq Addr] (mem : Addr → Data)
    (addr : Addr) (data : Data) : writeRow mem addr data true addr = data := by
  simp [writeRow]

theorem writeRow_other {Addr Data : Type} [DecidableEq Addr] (mem : Addr → Data)
    (addr query : Addr) (data : Data) (enable : Bool) (h : query ≠ addr) :
    writeRow mem addr data enable query = mem query := by
  simp [writeRow, h]

def encodeState (n : Nat) (f : Nat → Bool) : BitVec n :=
  (BitVec.ofBoolListLE ((List.range n).map f)).setWidth n

theorem encodeState_get {n : Nat} (f : Nat → Bool) (i : Nat) (h : i < n) :
    (encodeState n f).getLsbD i = f i := by
  rw [encodeState, BitVec.getLsbD_setWidth, BitVec.getLsb_ofBoolListLE]
  simp [h, List.getD, List.getElem?_eq_getElem, List.getElem?_range]

-- Keep the 40k-bit construction out of kernel reduction. The dependent
-- result exposes every in-range bit, with its proof checked here.
opaque stateBits (n : Nat) (f : Nat → Bool) :
    { x : BitVec n // ∀ i, i < n → x.getLsbD i = f i } :=
  ⟨encodeState n f, encodeState_get f⟩

theorem initBit {n i m v : Nat} (x : BitVec n) (h : x &&& BitVec.ofNat n m = BitVec.ofNat n v)
    (hi : i < n) (hm : m.testBit i = true) : x.getLsbD i = v.testBit i := by
  have e := congrArg (fun a : BitVec n => a.getLsbD i) h
  simpa only [BitVec.getLsbD_and, BitVec.getLsbD_ofNat, hi, decide_true,
    Bool.true_and, hm, Bool.and_true] using e

def pack (bits : List Bool) : Nat :=
  bits.foldr (fun bit acc => acc * 2 + (if bit then 1 else 0)) 0

def packChunks (chunks : List (List Bool)) : Nat :=
  chunks.foldr (fun bits high => (high <<< bits.length) ||| pack bits) 0

structure Gate (Op : Type) where
  op : Op
  a : Nat
  b : Nat
  c : Nat

def evalGates (evaluate : Op → Bool → Bool → Bool → Bool) (gates : Array (Gate Op))
    (wires : Array Bool) : Array Bool :=
  gates.foldl (fun values gate =>
    values.push (evaluate gate.op values[gate.a]! values[gate.b]! values[gate.c]!)) wires

inductive Event where
  | quiet
  | failed
  | hit
  deriving BEq, DecidableEq, Repr, Inhabited

theorem assertion_not_failed (b : Bool) :
    (if b then Event.failed else Event.quiet) ≠ Event.failed ↔ b = false := by
  cases b <;> decide

end RTL2Lean

namespace RTL2Lean

inductive GateOp where
  | notGate
  | andGate
  | orGate
  | xorGate
  | xnorGate
  | nandGate
  | norGate
  | muxGate
  | andnotGate
  | ornotGate

def evaluateGate (op : GateOp) (a b c : Bool) : Bool :=
  match op with
  | .notGate => !a
  | .andGate => a && b
  | .orGate => a || b
  | .xorGate => a != b
  | .xnorGate => a == b
  | .nandGate => !(a && b)
  | .norGate => !(a || b)
  | .muxGate => if a then b else c
  | .andnotGate => a && !b
  | .ornotGate => a || !b

end RTL2Lean
