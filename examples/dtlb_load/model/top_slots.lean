import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «io_requestor_0_req_bits_kill» : BitVec 1
  «io_requestor_0_req_valid» : BitVec 1
  «io_requestor_1_req_bits_kill» : BitVec 1
  «io_requestor_1_req_valid» : BitVec 1
  «io_requestor_2_req_bits_kill» : BitVec 1
  «io_requestor_2_req_valid» : BitVec 1
  «io_requestor_3_req_bits_kill» : BitVec 1
  «io_requestor_3_req_valid» : BitVec 1
  «reset» : BitVec 1
  «unused_in» : BitVec 1
  deriving Repr, Inhabited

structure Outputs where
  deriving Repr, Inhabited

structure State where
  regs : BitVec 9

structure Frame where
  outputs : Outputs
  events : Array RTL2Lean.Event
  enabledAssertions : Array Bool
  deriving Repr, Inhabited

def initialState (unconstrained : BitVec 9 := 0) : State :=
  { regs := (unconstrained &&& BitVec.ofNat _ 0x1ef) }

def init (state : State) : Prop :=
  (state.regs &&& BitVec.ofNat _ 0x10) = BitVec.ofNat _ 0x0

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
private def evaluate (clockEdge : Bool) (state : State) (input : Inputs) : State × Frame :=
  let n6 := input.«io_requestor_0_req_bits_kill».getLsbD 0
  let n5 := input.«io_requestor_0_req_valid».getLsbD 0
  let n8 := input.«io_requestor_1_req_bits_kill».getLsbD 0
  let n7 := input.«io_requestor_1_req_valid».getLsbD 0
  let n10 := input.«io_requestor_2_req_bits_kill».getLsbD 0
  let n9 := input.«io_requestor_2_req_valid».getLsbD 0
  let n12 := input.«io_requestor_3_req_bits_kill».getLsbD 0
  let n11 := input.«io_requestor_3_req_valid».getLsbD 0
  let n4 := input.«reset».getLsbD 0
  let n2 := input.«unused_in».getLsbD 0
  let n14 := state.regs.getLsbD 0
  let n16 := state.regs.getLsbD 1
  let n18 := state.regs.getLsbD 2
  let n20 := state.regs.getLsbD 3
  let n21 := state.regs.getLsbD 4
  let n51 := state.regs.getLsbD 5
  let n53 := state.regs.getLsbD 6
  let n55 := state.regs.getLsbD 7
  let n57 := state.regs.getLsbD 8
  let n23 := if n4 then false else n51
  let n25 := if n4 then false else n53
  let n27 := if n4 then false else n55
  let n29 := if n4 then false else n57
  let n30 := !n10
  let n35 := !n6
  let n36 := !n8
  let n37 := !n12
  let n45 := !n4
  let n46 := !n21
  let n34 := n23 != n20
  let n33 := n25 != n18
  let n42 := n25 || n23
  let n32 := n27 != n16
  let n31 := n29 != n14
  let n41 := n29 || n27
  let n24 := n9 && n30
  let n28 := n5 && n35
  let n26 := n7 && n36
  let n22 := n11 && n37
  let n49 := n46 || n4
  let n39 := n33 || n34
  let n38 := n31 || n32
  let n43 := n41 || n42
  let n17 := if n4 then false else n24
  let n54 := if n4 then false else n24
  let n13 := if n4 then false else n28
  let n58 := if n4 then false else n28
  let n15 := if n4 then false else n26
  let n56 := if n4 then false else n26
  let n19 := if n4 then false else n22
  let n52 := if n4 then false else n22
  let n40 := n38 || n39
  let n44 := !n43
  let n47 := !n40
  let n48 := n45 || n44
  let n50 := n49 || n47
  let ev_p0_goal_slots := if true && !n50 then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_reset := if true && !n48 then RTL2Lean.Event.failed else .quiet
  let next : State := { regs := if clockEdge then BitVec.ofNat _ (RTL2Lean.pack [n13, n15, n17, n19, true, n52, n54, n56, n58]) else BitVec.ofNat _ (RTL2Lean.pack [n14, n16, n18, n20, n21, n23, n25, n27, n29]) }
  (next, ⟨{  }, #[ev_p0_goal_slots, ev_p1_goal_reset], #[true, true]⟩)

def settle (state : State) (input : Inputs) : State × Outputs :=
  let (next, frame) := evaluate false state input
  (next, frame.outputs)

def step (state : State) (input : Inputs) : State × Frame :=
  evaluate true state input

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

def p0_goal_slots_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_slots_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_slots_holds f
def p0_goal_slots_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_slots_holds (frameAt s inputs n)

def p1_goal_reset_holds (frame : Frame) : Prop := frame.events[1]! ≠ .failed
def p1_goal_reset_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p1_goal_reset_holds f
def p1_goal_reset_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p1_goal_reset_holds (frameAt s inputs n)

end Model
