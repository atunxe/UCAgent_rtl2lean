import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «refill_idx_state_reg» : BitVec 47
  deriving Repr, Inhabited

structure Outputs where
  «victim» : BitVec 6
  deriving Repr, Inhabited

structure State where
  regs : BitVec 0

structure Frame where
  outputs : Outputs
  events : Array RTL2Lean.Event
  enabledAssertions : Array Bool
  deriving Repr, Inhabited

def initialState (_unconstrained : BitVec 0 := 0) : State :=
  { regs := 0 }

def init (state : State) : Prop :=
  True

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
def step (state : State) (input : Inputs) : State × Frame :=
  let n2 := input.«refill_idx_state_reg».getLsbD 0
  let n3 := input.«refill_idx_state_reg».getLsbD 1
  let n4 := input.«refill_idx_state_reg».getLsbD 2
  let n5 := input.«refill_idx_state_reg».getLsbD 3
  let n6 := input.«refill_idx_state_reg».getLsbD 4
  let n7 := input.«refill_idx_state_reg».getLsbD 5
  let n8 := input.«refill_idx_state_reg».getLsbD 6
  let n9 := input.«refill_idx_state_reg».getLsbD 7
  let n10 := input.«refill_idx_state_reg».getLsbD 8
  let n11 := input.«refill_idx_state_reg».getLsbD 9
  let n12 := input.«refill_idx_state_reg».getLsbD 10
  let n13 := input.«refill_idx_state_reg».getLsbD 11
  let n14 := input.«refill_idx_state_reg».getLsbD 12
  let n15 := input.«refill_idx_state_reg».getLsbD 13
  let n16 := input.«refill_idx_state_reg».getLsbD 14
  let n17 := input.«refill_idx_state_reg».getLsbD 15
  let n18 := input.«refill_idx_state_reg».getLsbD 16
  let n19 := input.«refill_idx_state_reg».getLsbD 17
  let n20 := input.«refill_idx_state_reg».getLsbD 18
  let n21 := input.«refill_idx_state_reg».getLsbD 19
  let n22 := input.«refill_idx_state_reg».getLsbD 20
  let n23 := input.«refill_idx_state_reg».getLsbD 21
  let n24 := input.«refill_idx_state_reg».getLsbD 22
  let n25 := input.«refill_idx_state_reg».getLsbD 23
  let n26 := input.«refill_idx_state_reg».getLsbD 24
  let n27 := input.«refill_idx_state_reg».getLsbD 25
  let n28 := input.«refill_idx_state_reg».getLsbD 26
  let n29 := input.«refill_idx_state_reg».getLsbD 27
  let n30 := input.«refill_idx_state_reg».getLsbD 28
  let n31 := input.«refill_idx_state_reg».getLsbD 29
  let n32 := input.«refill_idx_state_reg».getLsbD 30
  let n33 := input.«refill_idx_state_reg».getLsbD 31
  let n34 := input.«refill_idx_state_reg».getLsbD 32
  let n35 := input.«refill_idx_state_reg».getLsbD 33
  let n36 := input.«refill_idx_state_reg».getLsbD 34
  let n37 := input.«refill_idx_state_reg».getLsbD 35
  let n38 := input.«refill_idx_state_reg».getLsbD 36
  let n39 := input.«refill_idx_state_reg».getLsbD 37
  let n40 := input.«refill_idx_state_reg».getLsbD 38
  let n41 := input.«refill_idx_state_reg».getLsbD 39
  let n42 := input.«refill_idx_state_reg».getLsbD 40
  let n43 := input.«refill_idx_state_reg».getLsbD 41
  let n44 := input.«refill_idx_state_reg».getLsbD 42
  let n45 := input.«refill_idx_state_reg».getLsbD 43
  let n46 := input.«refill_idx_state_reg».getLsbD 44
  let n47 := input.«refill_idx_state_reg».getLsbD 45
  let n48 := input.«refill_idx_state_reg».getLsbD 46
  let n53 := if n48 then false else n32
  let n54 := if n23 then n22 else n19
  let n55 := if n30 then n29 else n26
  let n57 := if n31 then n30 else n23
  let n63 := if n47 then n46 else n39
  let n64 := if n32 then n31 else n16
  let n68 := if n16 then n15 else n8
  let n69 := if n35 then n34 else n33
  let n70 := if n38 then n37 else n36
  let n72 := if n39 then n38 else n35
  let n73 := if n42 then n41 else n40
  let n74 := if n45 then n44 else n43
  let n76 := if n46 then n45 else n42
  let n77 := if n4 then n3 else n2
  let n78 := if n7 then n6 else n5
  let n80 := if n8 then n7 else n4
  let n81 := if n11 then n10 else n9
  let n82 := if n14 then n13 else n12
  let n84 := if n15 then n14 else n11
  let n85 := if n19 then n18 else n17
  let n86 := if n22 then n21 else n20
  let n88 := if n26 then n25 else n24
  let n89 := if n29 then n28 else n27
  let n56 := if n31 then n55 else n54
  let n52 := if n48 then n47 else n64
  let n62 := if n32 then n57 else n68
  let n71 := if n39 then n70 else n69
  let n75 := if n46 then n74 else n73
  let n61 := if n47 then n76 else n72
  let n79 := if n8 then n78 else n77
  let n83 := if n15 then n82 else n81
  let n67 := if n16 then n84 else n80
  let n87 := if n23 then n86 else n85
  let n90 := if n30 then n89 else n88
  let n51 := if n48 then n63 else n62
  let n59 := if n47 then n75 else n71
  let n65 := if n16 then n83 else n79
  let n60 := if n32 then n56 else n67
  let n66 := if n31 then n90 else n87
  let n50 := if n48 then n61 else n60
  let n58 := if n32 then n66 else n65
  let n49 := if n48 then n59 else n58
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{ «victim» := BitVec.ofNat _ (RTL2Lean.pack [n49, n50, n51, n52, n53, n48]) }, #[], #[]⟩)

def runPrefix (state : State) : List Inputs → List Frame
  | [] => []
  | input :: tail =>
    let (next, frame) := step state input
    frame :: runPrefix next tail

def stateAt (state : State) (inputs : Nat → Inputs) : Nat → State
  | 0 => state
  | n + 1 => (step (stateAt state inputs n) (inputs n)).1

def frameAt (state : State) (inputs : Nat → Inputs) (n : Nat) : Frame :=
  (step (stateAt state inputs n) (inputs n)).2

def assumes (frame : Frame) : Bool :=
  let _ := frame; true

def admissible (state : State) (inputs : Nat → Inputs) : Prop :=
  init state ∧ (∀ n, assumes (frameAt state inputs n) = true)

def admissibleThrough (state : State) (inputs : Nat → Inputs) (cycle : Nat) : Prop :=
  ∀ n ≤ cycle, assumes (frameAt state inputs n) = true

end Model
