import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «state_0» : BitVec 4
  «state_1» : BitVec 4
  «state_2» : BitVec 4
  «state_3» : BitVec 4
  «state_4» : BitVec 4
  «state_5» : BitVec 4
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
  let n2 := input.«state_0».getLsbD 0
  let n3 := input.«state_0».getLsbD 1
  let n4 := input.«state_0».getLsbD 2
  let n5 := input.«state_0».getLsbD 3
  let n6 := input.«state_1».getLsbD 0
  let n7 := input.«state_1».getLsbD 1
  let n8 := input.«state_1».getLsbD 2
  let n9 := input.«state_1».getLsbD 3
  let n10 := input.«state_2».getLsbD 0
  let n11 := input.«state_2».getLsbD 1
  let n12 := input.«state_2».getLsbD 2
  let n13 := input.«state_2».getLsbD 3
  let n14 := input.«state_3».getLsbD 0
  let n15 := input.«state_3».getLsbD 1
  let n16 := input.«state_3».getLsbD 2
  let n17 := input.«state_3».getLsbD 3
  let n18 := input.«state_4».getLsbD 0
  let n19 := input.«state_4».getLsbD 1
  let n20 := input.«state_4».getLsbD 2
  let n21 := input.«state_4».getLsbD 3
  let n22 := input.«state_5».getLsbD 0
  let n23 := input.«state_5».getLsbD 1
  let n24 := input.«state_5».getLsbD 2
  let n25 := input.«state_5».getLsbD 3
  let n26 := !n10
  let n27 := !n17
  let n28 := !n14
  let n29 := !n21
  let n30 := !n18
  let n31 := !n4
  let n32 := !n3
  let n33 := !n8
  let n34 := !n7
  let n35 := !n12
  let n36 := !n11
  let n37 := !n16
  let n38 := !n15
  let n39 := !n20
  let n40 := !n19
  let n41 := !n24
  let n42 := !n23
  let n43 := !n5
  let n44 := !n2
  let n45 := !n9
  let n46 := !n6
  let n47 := !n13
  let n48 := !n25
  let n49 := !n22
  let n83 := n14 || n15
  let n84 := n16 || n17
  let n86 := n10 || n11
  let n87 := n12 || n13
  let n130 := n22 || n23
  let n131 := n24 || n25
  let n133 := n18 || n19
  let n134 := n20 || n21
  let n137 := n6 || n7
  let n138 := n8 || n9
  let n140 := n2 || n3
  let n141 := n4 || n5
  let n110 := n26 || n11
  let n107 := n16 || n27
  let n108 := n28 || n15
  let n105 := n20 || n29
  let n104 := n30 || n19
  let n119 := n31 || n5
  let n118 := n2 || n32
  let n122 := n33 || n9
  let n121 := n6 || n34
  let n99 := n35 || n13
  let n98 := n10 || n36
  let n96 := n37 || n17
  let n95 := n14 || n38
  let n94 := n39 || n21
  let n116 := n18 || n40
  let n114 := n41 || n25
  let n113 := n22 || n42
  let n92 := n4 || n43
  let n91 := n44 || n3
  let n89 := n8 || n45
  let n88 := n46 || n7
  let n111 := n12 || n47
  let n102 := n24 || n48
  let n101 := n49 || n23
  let n85 := n83 || n84
  let n136 := n86 || n87
  let n132 := n130 || n131
  let n135 := n133 || n134
  let n139 := n137 || n138
  let n142 := n140 || n141
  let n109 := n108 || n107
  let n106 := n104 || n105
  let n120 := n118 || n119
  let n123 := n121 || n122
  let n100 := n98 || n99
  let n97 := n95 || n96
  let n117 := n116 || n94
  let n115 := n113 || n114
  let n93 := n91 || n92
  let n90 := n88 || n89
  let n112 := n110 || n111
  let n103 := n101 || n102
  let n67 := !n85
  let n71 := !n136
  let n62 := !n132
  let n65 := !n135
  let n70 := !n139
  let n68 := !n142
  let n126 := !n109
  let n125 := !n106
  let n57 := !n120
  let n59 := !n123
  let n60 := !n100
  let n56 := !n97
  let n54 := !n117
  let n51 := !n115
  let n129 := !n93
  let n128 := !n90
  let n127 := !n112
  let n124 := !n103
  let n69 := n70 || n71
  let n156 := n68 || n70
  let n152 := n57 || n59
  let n58 := n59 || n60
  let n82 := n128 || n129
  let n80 := n126 || n127
  let n79 := n124 || n125
  let n66 := n68 || n69
  let n155 := n156 || n71
  let n151 := n152 || n60
  let n55 := n57 || n58
  let n148 := n82 || n127
  let n81 := n79 || n80
  let n64 := n66 || n67
  let n154 := n155 || n67
  let n150 := n151 || n56
  let n53 := n55 || n56
  let n147 := n148 || n126
  let n72 := n81 || n82
  let n61 := n64 || n65
  let n153 := n154 || n65
  let n149 := n150 || n54
  let n50 := n53 || n54
  let n146 := n147 || n125
  let n63 := n61 || n62
  let n77 := n153 || n62
  let n75 := n149 || n51
  let n52 := n50 || n51
  let n73 := n146 || n124
  let n78 := n63 != n77
  let n76 := n52 != n75
  let n74 := n72 != n73
  let n145 := !n78
  let n144 := !n76
  let n143 := !n74
  let ev_p0_goal_full := if true && !n145 then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_presence := if true && !n144 then RTL2Lean.Event.failed else .quiet
  let ev_p2_goal_notice := if true && !n143 then RTL2Lean.Event.failed else .quiet
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{  }, #[ev_p0_goal_full, ev_p1_goal_presence, ev_p2_goal_notice], #[true, true, true]⟩)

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

def p0_goal_full_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_full_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_full_holds f
def p0_goal_full_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_full_holds (frameAt s inputs n)

def p1_goal_presence_holds (frame : Frame) : Prop := frame.events[1]! ≠ .failed
def p1_goal_presence_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p1_goal_presence_holds f
def p1_goal_presence_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p1_goal_presence_holds (frameAt s inputs n)

def p2_goal_notice_holds (frame : Frame) : Prop := frame.events[2]! ≠ .failed
def p2_goal_notice_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p2_goal_notice_holds f
def p2_goal_notice_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p2_goal_notice_holds (frameAt s inputs n)

end Model
