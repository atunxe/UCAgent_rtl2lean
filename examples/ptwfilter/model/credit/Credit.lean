import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «counter» : BitVec 4
  «io_tlb_req_0_valid» : BitVec 1
  deriving Repr, Inhabited

structure Outputs where
  «io_tlb_req_0_ready» : BitVec 1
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
  let n2 := input.«counter».getLsbD 0
  let n3 := input.«counter».getLsbD 1
  let n4 := input.«counter».getLsbD 2
  let n5 := input.«counter».getLsbD 3
  let n6 := input.«io_tlb_req_0_valid».getLsbD 0
  let n14 := !n2
  let n15 := !n3
  let n16 := !false
  let n17 := !n4
  let n18 := !n5
  let n19 := n2 && n6
  let n31 := n5 && n4
  let n37 := n2 != n6
  let n48 := n2 || n3
  let n55 := !n6
  let n36 := n2 || n14
  let n30 := n16 && n16
  let n33 := n5 && n17
  let n49 := n4 || n18
  let n8 := n3 != n19
  let n20 := n3 && n19
  let n35 := n15 && n36
  let n28 := n30 && n30
  let n50 := n48 || n49
  let n9 := !n8
  let n10 := n4 != n20
  let n12 := n31 && n20
  let n21 := n4 && n20
  let n34 := n3 || n35
  let n26 := n28 && n28
  let n52 := !n50
  let n45 := n9 && n37
  let n11 := !n10
  let n13 := !n12
  let n22 := n5 != n21
  let n32 := n33 && n34
  let n23 := n26 && n26
  let n54 := n52 && n55
  let n44 := n8 || n45
  let n40 := n22 && n10
  let n43 := n22 && n11
  let n29 := n31 || n32
  let n41 := n43 && n44
  let n27 := n28 && n29
  let n42 := n40 || n41
  let n24 := n26 && n27
  let n38 := n13 && n42
  let n25 := n23 && n24
  let n39 := n12 || n38
  let n53 := !n25
  let n7 := !n39
  let n46 := n53 || n54
  let n47 := n7 != n46
  let n51 := !n47
  let ev_p0_goal_ready := if true && !n51 then RTL2Lean.Event.failed else .quiet
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{ «io_tlb_req_0_ready» := BitVec.ofNat _ (RTL2Lean.pack [n7]) }, #[ev_p0_goal_ready], #[true]⟩)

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

def p0_goal_ready_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_ready_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_ready_holds f
def p0_goal_ready_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_ready_holds (frameAt s inputs n)

end Model
