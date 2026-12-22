import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «io_in_gPbmt» : BitVec 2
  «io_in_gPerm_a» : BitVec 1
  «io_in_gPerm_af» : BitVec 1
  «io_in_gPerm_d» : BitVec 1
  «io_in_gPerm_pf» : BitVec 1
  «io_in_gPerm_r» : BitVec 1
  «io_in_gPerm_w» : BitVec 1
  «io_in_gPerm_x» : BitVec 1
  «io_in_info_mode» : BitVec 2
  «io_in_info_s1Mxr» : BitVec 1
  «io_in_info_s2Mxr» : BitVec 1
  «io_in_info_s2xlate» : BitVec 2
  «io_in_info_sum» : BitVec 1
  «io_in_info_translateEnable» : BitVec 1
  «io_in_pbmt» : BitVec 2
  «io_in_perm_a» : BitVec 1
  «io_in_perm_af» : BitVec 1
  «io_in_perm_d» : BitVec 1
  «io_in_perm_pf» : BitVec 1
  «io_in_perm_r» : BitVec 1
  «io_in_perm_u» : BitVec 1
  «io_in_perm_v» : BitVec 1
  «io_in_perm_w» : BitVec 1
  «io_in_perm_x» : BitVec 1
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
  let n29 := input.«io_in_gPbmt».getLsbD 0
  let n30 := input.«io_in_gPbmt».getLsbD 1
  let n23 := input.«io_in_gPerm_a».getLsbD 0
  let n21 := input.«io_in_gPerm_af».getLsbD 0
  let n22 := input.«io_in_gPerm_d».getLsbD 0
  let n20 := input.«io_in_gPerm_pf».getLsbD 0
  let n26 := input.«io_in_gPerm_r».getLsbD 0
  let n25 := input.«io_in_gPerm_w».getLsbD 0
  let n24 := input.«io_in_gPerm_x».getLsbD 0
  let n3 := input.«io_in_info_mode».getLsbD 0
  let n4 := input.«io_in_info_mode».getLsbD 1
  let n6 := input.«io_in_info_s1Mxr».getLsbD 0
  let n7 := input.«io_in_info_s2Mxr».getLsbD 0
  let n9 := input.«io_in_info_s2xlate».getLsbD 0
  let n10 := input.«io_in_info_s2xlate».getLsbD 1
  let n5 := input.«io_in_info_sum».getLsbD 0
  let n8 := input.«io_in_info_translateEnable».getLsbD 0
  let n27 := input.«io_in_pbmt».getLsbD 0
  let n28 := input.«io_in_pbmt».getLsbD 1
  let n15 := input.«io_in_perm_a».getLsbD 0
  let n12 := input.«io_in_perm_af».getLsbD 0
  let n14 := input.«io_in_perm_d».getLsbD 0
  let n11 := input.«io_in_perm_pf».getLsbD 0
  let n19 := input.«io_in_perm_r».getLsbD 0
  let n16 := input.«io_in_perm_u».getLsbD 0
  let n13 := input.«io_in_perm_v».getLsbD 0
  let n18 := input.«io_in_perm_w».getLsbD 0
  let n17 := input.«io_in_perm_x».getLsbD 0
  let n31 := !false
  let n32 := !n9
  let n33 := !n10
  let n34 := !n3
  let n45 := n7 && n24
  let n48 := !n23
  let n51 := n6 && n17
  let n54 := !n15
  let n60 := n19 || n18
  let n69 := n9 && n10
  let n87 := !n12
  let n90 := !n11
  let n95 := !n13
  let n97 := !n5
  let n100 := !n16
  let n116 := n29 || n30
  let n117 := n27 || n28
  let n128 := n3 || n4
  let n40 := n31 && n31
  let n44 := n9 || n32
  let n122 := n32 && n10
  let n85 := n9 || n33
  let n118 := n34 || n4
  let n46 := n26 || n45
  let n52 := n19 || n51
  let n61 := n60 || n17
  let n94 := n95 && n90
  let n155 := if n117 then n27 else n29
  let n156 := if n117 then n28 else n30
  let n99 := !n128
  let n43 := n40 && n40
  let n41 := n10 && n44
  let n123 := n122 && n40
  let n57 := n8 && n85
  let n65 := n85 && n12
  let n68 := !n85
  let n98 := !n118
  let n141 := n118 || n100
  let n50 := !n46
  let n129 := n23 && n46
  let n91 := !n61
  let n145 := n13 && n61
  let n92 := n94 && n87
  let n159 := if n9 then n155 else n29
  let n160 := if n9 then n156 else n30
  let n62 := n99 && n100
  let n35 := n43 && n43
  let n42 := n40 && n41
  let n124 := n123 && n43
  let n70 := n68 || n69
  let n135 := n68 || n116
  let n96 := n98 && n16
  let n142 := n141 || n5
  let n47 := n50 || n20
  let n130 := !n129
  let n89 := n91 && n13
  let n93 := n92 && n85
  let n157 := if n10 then n159 else n27
  let n158 := if n10 then n160 else n28
  let n36 := n35 && n35
  let n39 := n43 && n42
  let n125 := n124 && n35
  let n58 := n8 && n70
  let n66 := n70 && n21
  let n148 := if n135 then n29 else n27
  let n150 := if n135 then n30 else n28
  let n63 := n96 && n97
  let n147 := if n128 then n142 else n16
  let n49 := n47 || n48
  let n136 := n20 || n130
  let n86 := n89 && n90
  let n81 := !n93
  let n101 := if n8 then n157 else false
  let n104 := if n8 then n158 else false
  let n37 := n35 && n39
  let n114 := n125 && n36
  let n59 := n57 || n58
  let n67 := n65 || n66
  let n64 := n62 || n63
  let n146 := n147 && n15
  let n75 := n49 && n58
  let n88 := n86 && n87
  let n38 := n36 && n37
  let n71 := n67 && n59
  let n76 := !n67
  let n83 := !n64
  let n131 := n146 && n52
  let n78 := !n88
  let n113 := !n38
  let n149 := if n38 then n148 else n27
  let n151 := if n38 then n150 else n28
  let n72 := n75 && n76
  let n84 := n83 && n52
  let n132 := !n131
  let n115 := n113 || n114
  let n102 := if n8 then n149 else false
  let n105 := if n8 then n151 else false
  let n56 := !n84
  let n137 := n145 && n132
  let n126 := !n115
  let n103 := n101 != n102
  let n106 := n104 != n105
  let n53 := n56 || n11
  let n138 := n11 || n137
  let n127 := n126 || n114
  let n119 := n103 || n106
  let n55 := n53 || n54
  let n144 := n85 && n138
  let n139 := n127 && n21
  let n143 := n127 && n136
  let n133 := !n119
  let n82 := n55 && n57
  let n140 := n65 || n139
  let n152 := if n144 then false else n143
  let n80 := n82 && n76
  let n111 := if n8 then n140 else false
  let n154 := if n140 then false else n144
  let n153 := if n140 then false else n152
  let n77 := n80 && n81
  let n112 := n71 != n111
  let n109 := if n8 then n154 else false
  let n107 := if n8 then n153 else false
  let n79 := n77 && n78
  let n73 := !n79
  let n110 := n79 != n109
  let n74 := n72 && n73
  let n108 := n74 != n107
  let n120 := n108 || n110
  let n121 := n120 || n112
  let n134 := !n121
  let ev_p0_goal_fault := if true && !n134 then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_pbmt := if true && !n133 then RTL2Lean.Event.failed else .quiet
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{  }, #[ev_p0_goal_fault, ev_p1_goal_pbmt], #[true, true]⟩)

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

def p0_goal_fault_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_fault_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_fault_holds f
def p0_goal_fault_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_fault_holds (frameAt s inputs n)

def p1_goal_pbmt_holds (frame : Frame) : Prop := frame.events[1]! ≠ .failed
def p1_goal_pbmt_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p1_goal_pbmt_holds f
def p1_goal_pbmt_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p1_goal_pbmt_holds (frameAt s inputs n)

end Model
