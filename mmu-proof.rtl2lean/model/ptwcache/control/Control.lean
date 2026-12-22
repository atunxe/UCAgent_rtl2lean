import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «fence» : BitVec 1
  «fill» : BitVec 1
  «req» : BitVec 1
  «reset» : BitVec 1
  «take» : BitVec 1
  «wake» : BitVec 1
  deriving Repr, Inhabited

structure Outputs where
  «awake» : BitVec 1
  «ready» : BitVec 1
  «resp» : BitVec 1
  «stalls» : BitVec 6
  deriving Repr, Inhabited

structure State where
  regs : BitVec 22

structure Frame where
  outputs : Outputs
  events : Array RTL2Lean.Event
  enabledAssertions : Array Bool
  deriving Repr, Inhabited

def initialState (unconstrained : BitVec 22 := 0) : State :=
  { regs := (unconstrained &&& BitVec.ofNat _ 0x3c1fff) }

def init (state : State) : Prop :=
  (state.regs &&& BitVec.ofNat _ 0x3e000) = BitVec.ofNat _ 0x0

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
private def evaluate (clockEdge : Bool) (state : State) (input : Inputs) : State × Frame :=
  let n8 := input.«fence».getLsbD 0
  let n6 := input.«fill».getLsbD 0
  let n4 := input.«req».getLsbD 0
  let n3 := input.«reset».getLsbD 0
  let n5 := input.«take».getLsbD 0
  let n7 := input.«wake».getLsbD 0
  let n12 := state.regs.getLsbD 0
  let n13 := state.regs.getLsbD 1
  let n14 := state.regs.getLsbD 2
  let n15 := state.regs.getLsbD 3
  let n16 := state.regs.getLsbD 4
  let n17 := state.regs.getLsbD 5
  let n18 := state.regs.getLsbD 6
  let n19 := state.regs.getLsbD 7
  let n20 := state.regs.getLsbD 8
  let n21 := state.regs.getLsbD 9
  let n22 := state.regs.getLsbD 10
  let n23 := state.regs.getLsbD 11
  let n24 := state.regs.getLsbD 12
  let n32 := state.regs.getLsbD 13
  let n34 := state.regs.getLsbD 14
  let n36 := state.regs.getLsbD 15
  let n37 := state.regs.getLsbD 16
  let n38 := state.regs.getLsbD 17
  let n44 := state.regs.getLsbD 18
  let n135 := state.regs.getLsbD 19
  let n137 := state.regs.getLsbD 20
  let n139 := state.regs.getLsbD 21
  let n10 := if n3 then false else n135
  let n35 := n36 || n3
  let n41 := if n3 then false else n137
  let n43 := if n3 then false else n139
  let n63 := n7 && n6
  let n67 := !n8
  let n68 := !n5
  let n71 := n12 != n14
  let n83 := n19 && n17
  let n85 := n18 || n20
  let n86 := n22 || n24
  let n89 := !n7
  let n90 := !n6
  let n91 := !n32
  let n106 := !n3
  let n110 := n3 || n38
  let n133 := n6 && n4
  let n46 := !n10
  let n92 := n37 && n10
  let n50 := !n41
  let n48 := !n43
  let n11 := !n63
  let n55 := n68 && n10
  let n84 := n71 || n16
  let n108 := n91 || n3
  let n31 := n34 && n106
  let n33 := n36 && n106
  let n122 := n38 && n106
  let n98 := n110 && n10
  let n47 := n46 || n5
  let n93 := !n92
  let n52 := n11 && n7
  let n87 := n84 || n85
  let n128 := n33 && n67
  let n130 := n33 && n8
  let n132 := n33 && n4
  let n121 := n122 && n67
  let n99 := !n98
  let n49 := n48 || n47
  let n54 := n43 && n47
  let n69 := !n47
  let n53 := n6 || n52
  let n88 := n87 || n86
  let n116 := n128 && n4
  let n96 := n130 && n10
  let n129 := n130 && n4
  let n120 := n121 && n4
  let n51 := n50 || n49
  let n57 := n41 && n49
  let n70 := !n49
  let n56 := n54 || n55
  let n58 := n69 && n43
  let n65 := !n53
  let n107 := !n88
  let n115 := n116 && n7
  let n127 := n116 && n90
  let n97 := !n96
  let n119 := n120 && n6
  let n66 := n4 && n51
  let n61 := n70 && n41
  let n39 := n67 && n56
  let n59 := n57 || n58
  let n9 := n51 && n65
  let n109 := n108 || n107
  let n114 := n115 && n6
  let n126 := n127 && n89
  let n117 := n119 && n89
  let n60 := n66 && n65
  let n136 := if n3 then false else n39
  let n42 := n67 && n59
  let n64 := !n9
  let n94 := n129 && n9
  let n102 := n133 && n9
  let n111 := n11 || n9
  let n131 := n132 && n9
  let n62 := n60 || n61
  let n140 := if n3 then false else n42
  let n45 := n4 && n64
  let n112 := n114 && n64
  let n118 := n117 && n64
  let n125 := n126 && n64
  let n95 := !n94
  let n103 := !n102
  let n104 := n63 && n111
  let n100 := n131 && n10
  let n40 := n67 && n62
  let n72 := n13 && n45
  let n82 := n13 != n45
  let n113 := n112 && n63
  let n123 := n125 && n10
  let n105 := !n104
  let n101 := !n100
  let n138 := if n3 then false else n40
  let n73 := n15 != n72
  let n74 := n15 && n72
  let n25 := if n3 then false else n82
  let n124 := n123 && n68
  let n26 := if n3 then false else n73
  let n75 := n17 != n74
  let n76 := n17 && n74
  let n78 := n83 && n74
  let n27 := if n3 then false else n75
  let n77 := n19 != n76
  let n79 := n21 != n78
  let n80 := n21 && n78
  let n28 := if n3 then false else n77
  let n29 := if n3 then false else n79
  let n81 := n23 != n80
  let n30 := if n3 then false else n81
  let ev_p0_goal_conflict := if true && !n105 then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_block := if true && !n103 then RTL2Lean.Event.failed else .quiet
  let ev_p2_goal_overlap := if true && !n101 then RTL2Lean.Event.failed else .quiet
  let ev_p3_goal_reset := if true && !n99 then RTL2Lean.Event.failed else .quiet
  let ev_p4_goal_cancel := if true && !n97 then RTL2Lean.Event.failed else .quiet
  let ev_p5_goal_admit := if true && !n95 then RTL2Lean.Event.failed else .quiet
  let ev_p6_goal_clear := if true && !n93 then RTL2Lean.Event.failed else .quiet
  let ev_p7_goal_count := if true && !n109 then RTL2Lean.Event.failed else .quiet
  let ev_p8_goal_full := if true && n124 then RTL2Lean.Event.hit else .quiet
  let ev_p9_goal_empty := if true && n118 then RTL2Lean.Event.hit else .quiet
  let ev_p10_goal_wait := if true && n113 then RTL2Lean.Event.hit else .quiet
  let next : State := { regs := if clockEdge then BitVec.ofNat _ (RTL2Lean.pack [n44, n25, n13, n26, n15, n27, n17, n28, n19, n29, n21, n30, n23, n31, n33, n35, n8, n3, n45, n136, n138, n140]) else BitVec.ofNat _ (RTL2Lean.pack [n12, n13, n14, n15, n16, n17, n18, n19, n20, n21, n22, n23, n24, n32, n34, n36, n37, n38, n44, n10, n41, n43]) }
  (next, ⟨{ «awake» := BitVec.ofNat _ (RTL2Lean.pack [n11]), «ready» := BitVec.ofNat _ (RTL2Lean.pack [n9]), «resp» := BitVec.ofNat _ (RTL2Lean.pack [n10]), «stalls» := BitVec.ofNat _ (RTL2Lean.pack [n12, false, false, false, false, false]) }, #[ev_p0_goal_conflict, ev_p1_goal_block, ev_p2_goal_overlap, ev_p3_goal_reset, ev_p4_goal_cancel, ev_p5_goal_admit, ev_p6_goal_clear, ev_p7_goal_count, ev_p8_goal_full, ev_p9_goal_empty, ev_p10_goal_wait], #[true, true, true, true, true, true, true, true, false, false, false]⟩)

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

def p0_goal_conflict_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_conflict_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_conflict_holds f
def p0_goal_conflict_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_conflict_holds (frameAt s inputs n)

def p1_goal_block_holds (frame : Frame) : Prop := frame.events[1]! ≠ .failed
def p1_goal_block_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p1_goal_block_holds f
def p1_goal_block_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p1_goal_block_holds (frameAt s inputs n)

def p2_goal_overlap_holds (frame : Frame) : Prop := frame.events[2]! ≠ .failed
def p2_goal_overlap_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p2_goal_overlap_holds f
def p2_goal_overlap_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p2_goal_overlap_holds (frameAt s inputs n)

def p3_goal_reset_holds (frame : Frame) : Prop := frame.events[3]! ≠ .failed
def p3_goal_reset_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p3_goal_reset_holds f
def p3_goal_reset_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p3_goal_reset_holds (frameAt s inputs n)

def p4_goal_cancel_holds (frame : Frame) : Prop := frame.events[4]! ≠ .failed
def p4_goal_cancel_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p4_goal_cancel_holds f
def p4_goal_cancel_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p4_goal_cancel_holds (frameAt s inputs n)

def p5_goal_admit_holds (frame : Frame) : Prop := frame.events[5]! ≠ .failed
def p5_goal_admit_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p5_goal_admit_holds f
def p5_goal_admit_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p5_goal_admit_holds (frameAt s inputs n)

def p6_goal_clear_holds (frame : Frame) : Prop := frame.events[6]! ≠ .failed
def p6_goal_clear_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p6_goal_clear_holds f
def p6_goal_clear_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p6_goal_clear_holds (frameAt s inputs n)

def p7_goal_count_holds (frame : Frame) : Prop := frame.events[7]! ≠ .failed
def p7_goal_count_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p7_goal_count_holds f
def p7_goal_count_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p7_goal_count_holds (frameAt s inputs n)

def p8_goal_full_hit (frame : Frame) : Prop := frame.events[8]! = .hit
def p8_goal_full_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p8_goal_full_hit f

def p9_goal_empty_hit (frame : Frame) : Prop := frame.events[9]! = .hit
def p9_goal_empty_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p9_goal_empty_hit f

def p10_goal_wait_hit (frame : Frame) : Prop := frame.events[10]! = .hit
def p10_goal_wait_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p10_goal_wait_hit f

end Model
