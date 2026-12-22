import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «io_hptw_resp_bits_h_resp_entry_perm_r» : BitVec 1
  «io_hptw_resp_bits_h_resp_gaf» : BitVec 1
  «io_hptw_resp_bits_h_resp_gpf» : BitVec 1
  «io_pmp_0_resp_ld» : BitVec 1
  «io_pmp_0_resp_mmio» : BitVec 1
  «io_pmp_1_resp_ld» : BitVec 1
  «io_pmp_1_resp_mmio» : BitVec 1
  deriving Repr, Inhabited

structure Outputs where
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
  let n8 := input.«io_hptw_resp_bits_h_resp_entry_perm_r».getLsbD 0
  let n6 := input.«io_hptw_resp_bits_h_resp_gaf».getLsbD 0
  let n7 := input.«io_hptw_resp_bits_h_resp_gpf».getLsbD 0
  let n2 := input.«io_pmp_0_resp_ld».getLsbD 0
  let n3 := input.«io_pmp_0_resp_mmio».getLsbD 0
  let n4 := input.«io_pmp_1_resp_ld».getLsbD 0
  let n5 := input.«io_pmp_1_resp_mmio».getLsbD 0
  let n9 := !true
  let n13 := n4 || n5
  let n15 := n2 || n3
  let n17 := !n6
  let n18 := !n8
  let n24 := !n7
  let n14 := n13 != n13
  let n16 := n15 != n15
  let n19 := n17 && n18
  let n28 := n8 && n24
  let n21 := n14 || n9
  let n22 := n16 || n9
  let n20 := n19 || n6
  let n23 := n28 && n17
  let n26 := !n21
  let n27 := !n22
  let n10 := n20 || n7
  let n11 := !n23
  let n29 := n27 && n26
  let n12 := n10 != n11
  let n25 := !n12
  let ev_p0_goal_pmp := if true && !n29 then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_permission := if true && !n25 then RTL2Lean.Event.failed else .quiet
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{  }, #[ev_p0_goal_pmp, ev_p1_goal_permission], #[true, true]⟩)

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

def p0_goal_pmp_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_pmp_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_pmp_holds f
def p0_goal_pmp_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_pmp_holds (frameAt s inputs n)

def p1_goal_permission_holds (frame : Frame) : Prop := frame.events[1]! ≠ .failed
def p1_goal_permission_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p1_goal_permission_holds f
def p1_goal_permission_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p1_goal_permission_holds (frameAt s inputs n)

end Model
