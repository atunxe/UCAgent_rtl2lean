import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «io_in_valid» : BitVec 1
  «io_mem_req_mask_0» : BitVec 1
  «io_mem_req_ready» : BitVec 1
  «io_mem_req_valid_0» : BitVec 1
  «io_out_ready» : BitVec 1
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
  regs : BitVec 12

structure Frame where
  outputs : Outputs
  events : Array RTL2Lean.Event
  enabledAssertions : Array Bool
  deriving Repr, Inhabited

def initialState (unconstrained : BitVec 12 := 0) : State :=
  { regs := unconstrained }

def init (state : State) : Prop :=
  True

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
def step (state : State) (input : Inputs) : State × Frame :=
  let n27 := input.«io_in_valid».getLsbD 0
  let n30 := input.«io_mem_req_mask_0».getLsbD 0
  let n28 := input.«io_mem_req_ready».getLsbD 0
  let n29 := input.«io_mem_req_valid_0».getLsbD 0
  let n31 := input.«io_out_ready».getLsbD 0
  let n3 := input.«state_0».getLsbD 0
  let n4 := input.«state_0».getLsbD 1
  let n5 := input.«state_0».getLsbD 2
  let n6 := input.«state_0».getLsbD 3
  let n7 := input.«state_1».getLsbD 0
  let n8 := input.«state_1».getLsbD 1
  let n9 := input.«state_1».getLsbD 2
  let n10 := input.«state_1».getLsbD 3
  let n11 := input.«state_2».getLsbD 0
  let n12 := input.«state_2».getLsbD 1
  let n13 := input.«state_2».getLsbD 2
  let n14 := input.«state_2».getLsbD 3
  let n15 := input.«state_3».getLsbD 0
  let n16 := input.«state_3».getLsbD 1
  let n17 := input.«state_3».getLsbD 2
  let n18 := input.«state_3».getLsbD 3
  let n19 := input.«state_4».getLsbD 0
  let n20 := input.«state_4».getLsbD 1
  let n21 := input.«state_4».getLsbD 2
  let n22 := input.«state_4».getLsbD 3
  let n23 := input.«state_5».getLsbD 0
  let n24 := input.«state_5».getLsbD 1
  let n25 := input.«state_5».getLsbD 2
  let n26 := input.«state_5».getLsbD 3
  let n32 := state.regs.getLsbD 0
  let n33 := state.regs.getLsbD 1
  let n34 := state.regs.getLsbD 2
  let n35 := state.regs.getLsbD 3
  let n36 := state.regs.getLsbD 4
  let n37 := state.regs.getLsbD 5
  let n41 := state.regs.getLsbD 6
  let n42 := state.regs.getLsbD 7
  let n44 := state.regs.getLsbD 8
  let n45 := state.regs.getLsbD 9
  let n47 := state.regs.getLsbD 10
  let n48 := state.regs.getLsbD 11
  let n43 := n28 && n29
  let n50 := !n23
  let n51 := !n19
  let n52 := !n15
  let n53 := !n13
  let n54 := !n11
  let n55 := !n9
  let n56 := !n7
  let n57 := !n5
  let n58 := !n3
  let n59 := !n12
  let n60 := !n17
  let n61 := !n16
  let n62 := !n21
  let n63 := !n20
  let n64 := !n25
  let n65 := !n24
  let n66 := !n33
  let n67 := !n4
  let n68 := !n8
  let n112 := n7 || n8
  let n113 := n9 || n10
  let n147 := n23 || n24
  let n148 := n25 || n26
  let n150 := n19 || n20
  let n151 := n21 || n22
  let n153 := n15 || n16
  let n154 := n17 || n18
  let n156 := n3 || n4
  let n157 := n5 || n6
  let n159 := n11 || n12
  let n160 := n13 || n14
  let n121 := n50 || n24
  let n124 := n51 || n20
  let n129 := n52 || n16
  let n133 := n53 || n14
  let n132 := n54 || n12
  let n116 := n55 || n10
  let n135 := n56 || n8
  let n119 := n57 || n6
  let n137 := n58 || n4
  let n145 := n11 || n59
  let n130 := n60 || n18
  let n143 := n15 || n61
  let n125 := n62 || n22
  let n141 := n19 || n63
  let n122 := n64 || n26
  let n139 := n23 || n65
  let n127 := n66 || n35
  let n118 := n3 || n67
  let n115 := n7 || n68
  let n114 := n112 || n113
  let n149 := n147 || n148
  let n152 := n150 || n151
  let n155 := n153 || n154
  let n158 := n156 || n157
  let n161 := n159 || n160
  let n134 := n132 || n133
  let n136 := n135 || n116
  let n138 := n137 || n119
  let n146 := n145 || n133
  let n131 := n129 || n130
  let n144 := n143 || n130
  let n126 := n124 || n125
  let n142 := n141 || n125
  let n123 := n121 || n122
  let n140 := n139 || n122
  let n128 := n127 || n37
  let n120 := n118 || n119
  let n117 := n115 || n116
  let n89 := !n114
  let n81 := !n149
  let n84 := !n152
  let n86 := !n155
  let n87 := !n158
  let n90 := !n161
  let n106 := !n134
  let n105 := !n136
  let n108 := !n138
  let n79 := !n146
  let n103 := !n131
  let n75 := !n144
  let n100 := !n126
  let n73 := !n142
  let n101 := !n123
  let n70 := !n140
  let n162 := !n128
  let n76 := !n120
  let n78 := !n117
  let n88 := n89 || n90
  let n95 := n105 && n106
  let n107 := n105 != n106
  let n92 := n100 && n101
  let n102 := n100 != n101
  let n77 := n78 || n79
  let n85 := n87 || n88
  let n96 := n108 && n107
  let n109 := n108 != n107
  let n93 := n103 && n102
  let n104 := n103 != n102
  let n74 := n76 || n77
  let n83 := n85 || n86
  let n97 := n95 != n96
  let n94 := n92 != n93
  let n38 := n109 != n104
  let n99 := n109 && n104
  let n72 := n74 || n75
  let n80 := n83 || n84
  let n98 := n97 != n94
  let n110 := n97 && n94
  let n69 := n72 || n73
  let n82 := n80 || n81
  let n39 := n98 != n99
  let n111 := n98 && n99
  let n71 := n69 || n70
  let n49 := n82 && n27
  let n91 := !n82
  let n40 := n110 || n111
  let n163 := n49 && n71
  let n46 := n27 && n91
  let n164 := n163 && n31
  let n165 := n46 && n30
  let ev_p0_goal_blocked := if true && n165 then RTL2Lean.Event.hit else .quiet
  let ev_p1_goal_overlap := if true && n164 then RTL2Lean.Event.hit else .quiet
  let ev_p2_goal_perf0 := if true && n48 then RTL2Lean.Event.hit else .quiet
  let ev_p3_goal_perf1 := if true && n45 then RTL2Lean.Event.hit else .quiet
  let ev_p4_goal_perf2 := if true && n42 then RTL2Lean.Event.hit else .quiet
  let ev_p5_goal_perf3 := if true && n162 then RTL2Lean.Event.hit else .quiet
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack [n38, n32, n39, n34, n40, n36, n43, n41, n46, n44, n49, n47]) }
  (next, ⟨{  }, #[ev_p0_goal_blocked, ev_p1_goal_overlap, ev_p2_goal_perf0, ev_p3_goal_perf1, ev_p4_goal_perf2, ev_p5_goal_perf3], #[false, false, false, false, false, false]⟩)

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

def p0_goal_blocked_hit (frame : Frame) : Prop := frame.events[0]! = .hit
def p0_goal_blocked_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p0_goal_blocked_hit f

def p1_goal_overlap_hit (frame : Frame) : Prop := frame.events[1]! = .hit
def p1_goal_overlap_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p1_goal_overlap_hit f

def p2_goal_perf0_hit (frame : Frame) : Prop := frame.events[2]! = .hit
def p2_goal_perf0_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p2_goal_perf0_hit f

def p3_goal_perf1_hit (frame : Frame) : Prop := frame.events[3]! = .hit
def p3_goal_perf1_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p3_goal_perf1_hit f

def p4_goal_perf2_hit (frame : Frame) : Prop := frame.events[4]! = .hit
def p4_goal_perf2_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p4_goal_perf2_hit f

def p5_goal_perf3_hit (frame : Frame) : Prop := frame.events[5]! = .hit
def p5_goal_perf3_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p5_goal_perf3_hit f

end Model
