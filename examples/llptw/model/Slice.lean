import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «_bitmap_arb_io_out_valid» : BitVec 1
  «_hptw_req_arb_io_out_valid» : BitVec 1
  «_mem_arb_io_out_valid» : BitVec 1
  «io_csr_hgatp_changed» : BitVec 1
  «io_csr_priv_virt_changed» : BitVec 1
  «io_csr_satp_changed» : BitVec 1
  «io_csr_vsatp_changed» : BitVec 1
  «io_hptw_req_ready» : BitVec 1
  «io_sfence_valid» : BitVec 1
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
  let n10 := input.«_bitmap_arb_io_out_valid».getLsbD 0
  let n8 := input.«_hptw_req_arb_io_out_valid».getLsbD 0
  let n9 := input.«_mem_arb_io_out_valid».getLsbD 0
  let n5 := input.«io_csr_hgatp_changed».getLsbD 0
  let n6 := input.«io_csr_priv_virt_changed».getLsbD 0
  let n3 := input.«io_csr_satp_changed».getLsbD 0
  let n4 := input.«io_csr_vsatp_changed».getLsbD 0
  let n7 := input.«io_hptw_req_ready».getLsbD 0
  let n2 := input.«io_sfence_valid».getLsbD 0
  let n13 := n7 && n8
  let n22 := n2 || n3
  let n20 := n22 || n4
  let n21 := n20 || n5
  let n18 := n21 || n6
  let n11 := !n18
  let n12 := n10 && n11
  let n14 := n13 && n11
  let n15 := n9 && n11
  let n19 := !n14
  let n25 := n15 || n12
  let n23 := n19 || n7
  let n16 := n25 || n14
  let n17 := !n16
  let n24 := n11 || n17
  let ev_p0_goal_handshake := if true && !n23 then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_cancel := if true && !n24 then RTL2Lean.Event.failed else .quiet
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{  }, #[ev_p0_goal_handshake, ev_p1_goal_cancel], #[true, true]⟩)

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

def p0_goal_handshake_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_handshake_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_handshake_holds f
def p0_goal_handshake_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_handshake_holds (frameAt s inputs n)

def p1_goal_cancel_holds (frame : Frame) : Prop := frame.events[1]! ≠ .failed
def p1_goal_cancel_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p1_goal_cancel_holds f
def p1_goal_cancel_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p1_goal_cancel_holds (frameAt s inputs n)

end Model
