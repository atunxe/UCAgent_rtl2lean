import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «entries_0_req_info_s2xlate» : BitVec 2
  «gStagePf» : BitVec 1
  «io_csr_mbmc_BME» : BitVec 1
  «io_csr_mbmc_CMODE» : BitVec 1
  «vsStagePf» : BitVec 1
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
  let n4 := input.«entries_0_req_info_s2xlate».getLsbD 0
  let n5 := input.«entries_0_req_info_s2xlate».getLsbD 1
  let n7 := input.«gStagePf».getLsbD 0
  let n2 := input.«io_csr_mbmc_BME».getLsbD 0
  let n3 := input.«io_csr_mbmc_CMODE».getLsbD 0
  let n6 := input.«vsStagePf».getLsbD 0
  let n12 := !true
  let n13 := !n5
  let n14 := !n4
  let n20 := n4 && n5
  let n24 := !n3
  let n32 := !n6
  let n35 := n6 || n7
  let n25 := n14 || n13
  let n15 := n20 && n7
  let n21 := n2 && n24
  let n18 := !n35
  let n16 := n6 || n15
  let n36 := n21 && n32
  let n17 := n20 && n18
  let n22 := !n16
  let n19 := n17 != n18
  let n26 := n17 || n12
  let n23 := n21 && n22
  let n29 := n19 || n12
  let n10 := if n17 then false else n23
  let n38 := !n23
  let n11 := !n10
  let n8 := if n17 then true else n38
  let n9 := !n8
  let n27 := n8 || n11
  let n30 := n9 || n10
  let n28 := n26 || n27
  let n31 := n29 || n30
  let n37 := n28 || n36
  let n33 := !n31
  let n34 := n25 || n33
  let ev_p0_goal_entry := if true && !n37 then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_stage := if true && !n34 then RTL2Lean.Event.failed else .quiet
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{  }, #[ev_p0_goal_entry, ev_p1_goal_stage], #[true, true]⟩)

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

def p0_goal_entry_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_entry_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_entry_holds f
def p0_goal_entry_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_entry_holds (frameAt s inputs n)

def p1_goal_stage_holds (frame : Frame) : Prop := frame.events[1]! ≠ .failed
def p1_goal_stage_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p1_goal_stage_holds f
def p1_goal_stage_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p1_goal_stage_holds (frameAt s inputs n)

end Model
