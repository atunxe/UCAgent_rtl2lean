import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «auto_out_d_bits_source» : BitVec 4
  «flush» : BitVec 1
  «hptw_bypassed» : BitVec 1
  «refill_helper_3» : BitVec 1
  «stale» : BitVec 16
  deriving Repr, Inhabited

structure Outputs where
  «write» : BitVec 1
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
  let n5 := input.«auto_out_d_bits_source».getLsbD 0
  let n6 := input.«auto_out_d_bits_source».getLsbD 1
  let n7 := input.«auto_out_d_bits_source».getLsbD 2
  let n8 := input.«auto_out_d_bits_source».getLsbD 3
  let n2 := input.«flush».getLsbD 0
  let n4 := input.«hptw_bypassed».getLsbD 0
  let n3 := input.«refill_helper_3».getLsbD 0
  let n9 := input.«stale».getLsbD 0
  let n10 := input.«stale».getLsbD 1
  let n11 := input.«stale».getLsbD 2
  let n12 := input.«stale».getLsbD 3
  let n13 := input.«stale».getLsbD 4
  let n14 := input.«stale».getLsbD 5
  let n15 := input.«stale».getLsbD 6
  let n16 := input.«stale».getLsbD 7
  let n17 := input.«stale».getLsbD 8
  let n18 := input.«stale».getLsbD 9
  let n19 := input.«stale».getLsbD 10
  let n20 := input.«stale».getLsbD 11
  let n21 := input.«stale».getLsbD 12
  let n22 := input.«stale».getLsbD 13
  let n23 := input.«stale».getLsbD 14
  let n24 := input.«stale».getLsbD 15
  let n26 := !n7
  let n27 := !n6
  let n28 := !n5
  let n67 := !n2
  let n68 := !n8
  let n100 := if n5 then n10 else n9
  let n101 := if n5 then n12 else n11
  let n103 := if n5 then n14 else n13
  let n104 := if n5 then n16 else n15
  let n106 := if n5 then n18 else n17
  let n107 := if n5 then n20 else n19
  let n109 := if n5 then n22 else n21
  let n110 := if n5 then n24 else n23
  let n124 := if n6 then false else n5
  let n126 := if n6 then n5 else false
  let n86 := n26 || n8
  let n85 := n5 || n27
  let n88 := n28 || n27
  let n123 := if n6 then false else n28
  let n125 := if n6 then n28 else false
  let n66 := n3 && n68
  let n102 := if n6 then n101 else n100
  let n105 := if n6 then n104 else n103
  let n108 := if n6 then n107 else n106
  let n111 := if n6 then n110 else n109
  let n116 := if n7 then false else n124
  let n120 := if n7 then n124 else false
  let n118 := if n7 then false else n126
  let n122 := if n7 then n126 else false
  let n87 := n85 || n86
  let n89 := n88 || n86
  let n115 := if n7 then false else n123
  let n119 := if n7 then n123 else false
  let n117 := if n7 then false else n125
  let n121 := if n7 then n125 else false
  let n63 := n66 && n67
  let n112 := if n7 then n105 else n102
  let n113 := if n7 then n111 else n108
  let n31 := if n8 then false else n116
  let n47 := if n8 then n116 else false
  let n39 := if n8 then false else n120
  let n55 := if n8 then n120 else false
  let n35 := if n8 then false else n118
  let n51 := if n8 then n118 else false
  let n43 := if n8 then false else n122
  let n59 := if n8 then n122 else false
  let n92 := !n87
  let n61 := !n89
  let n29 := if n8 then false else n115
  let n45 := if n8 then n115 else false
  let n37 := if n8 then false else n119
  let n53 := if n8 then n119 else false
  let n33 := if n8 then false else n117
  let n49 := if n8 then n117 else false
  let n41 := if n8 then false else n121
  let n57 := if n8 then n121 else false
  let n114 := if n8 then n113 else n112
  let n32 := n31 && n10
  let n48 := n47 && n18
  let n40 := n39 && n14
  let n56 := n55 && n22
  let n36 := n35 && n12
  let n52 := n51 && n20
  let n44 := n43 && n16
  let n60 := n59 && n24
  let n98 := n92 && n3
  let n62 := n61 && n4
  let n30 := n29 && n9
  let n46 := n45 && n17
  let n38 := n37 && n13
  let n54 := n53 && n21
  let n34 := n33 && n11
  let n50 := n49 && n19
  let n42 := n41 && n15
  let n58 := n57 && n23
  let n64 := !n114
  let n97 := n98 && n67
  let n69 := !n62
  let n70 := n30 || n32
  let n74 := n46 || n48
  let n72 := n38 || n40
  let n76 := n54 || n56
  let n71 := n34 || n36
  let n75 := n50 || n52
  let n73 := n42 || n44
  let n77 := n58 || n60
  let n65 := n63 && n64
  let n95 := n97 && n15
  let n78 := n70 || n71
  let n80 := n74 || n75
  let n79 := n72 || n73
  let n81 := n76 || n77
  let n25 := n65 && n69
  let n82 := n78 || n79
  let n83 := n80 || n81
  let n91 := !n25
  let n99 := n98 && n25
  let n84 := n82 || n83
  let n96 := n95 && n91
  let n90 := !n84
  let n93 := n67 && n90
  let n94 := n91 || n93
  let ev_p0_goal_drop := if true && !n94 then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_fresh := if true && n99 then RTL2Lean.Event.hit else .quiet
  let ev_p2_goal_stale := if true && n96 then RTL2Lean.Event.hit else .quiet
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{ «write» := BitVec.ofNat _ (RTL2Lean.pack [n25]) }, #[ev_p0_goal_drop, ev_p1_goal_fresh, ev_p2_goal_stale], #[true, false, false]⟩)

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

def p0_goal_drop_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_drop_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_drop_holds f
def p0_goal_drop_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_drop_holds (frameAt s inputs n)

def p1_goal_fresh_hit (frame : Frame) : Prop := frame.events[1]! = .hit
def p1_goal_fresh_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p1_goal_fresh_hit f

def p2_goal_stale_hit (frame : Frame) : Prop := frame.events[2]! = .hit
def p2_goal_stale_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p2_goal_stale_hit f

end Model
