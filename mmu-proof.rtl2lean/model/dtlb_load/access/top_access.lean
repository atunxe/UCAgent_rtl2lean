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
  «io_in_info_cmd» : BitVec 3
  «io_in_info_hlvx» : BitVec 1
  «io_in_info_ifetch» : BitVec 1
  «io_in_info_isHyper» : BitVec 1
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
  let n34 := input.«io_in_gPbmt».getLsbD 0
  let n35 := input.«io_in_gPbmt».getLsbD 1
  let n28 := input.«io_in_gPerm_a».getLsbD 0
  let n26 := input.«io_in_gPerm_af».getLsbD 0
  let n27 := input.«io_in_gPerm_d».getLsbD 0
  let n25 := input.«io_in_gPerm_pf».getLsbD 0
  let n31 := input.«io_in_gPerm_r».getLsbD 0
  let n30 := input.«io_in_gPerm_w».getLsbD 0
  let n29 := input.«io_in_gPerm_x».getLsbD 0
  let n2 := input.«io_in_info_cmd».getLsbD 0
  let n3 := input.«io_in_info_cmd».getLsbD 1
  let n4 := input.«io_in_info_cmd».getLsbD 2
  let n5 := input.«io_in_info_hlvx».getLsbD 0
  let n11 := input.«io_in_info_ifetch».getLsbD 0
  let n15 := input.«io_in_info_isHyper».getLsbD 0
  let n6 := input.«io_in_info_mode».getLsbD 0
  let n7 := input.«io_in_info_mode».getLsbD 1
  let n9 := input.«io_in_info_s1Mxr».getLsbD 0
  let n10 := input.«io_in_info_s2Mxr».getLsbD 0
  let n13 := input.«io_in_info_s2xlate».getLsbD 0
  let n14 := input.«io_in_info_s2xlate».getLsbD 1
  let n8 := input.«io_in_info_sum».getLsbD 0
  let n12 := input.«io_in_info_translateEnable».getLsbD 0
  let n32 := input.«io_in_pbmt».getLsbD 0
  let n33 := input.«io_in_pbmt».getLsbD 1
  let n20 := input.«io_in_perm_a».getLsbD 0
  let n17 := input.«io_in_perm_af».getLsbD 0
  let n19 := input.«io_in_perm_d».getLsbD 0
  let n16 := input.«io_in_perm_pf».getLsbD 0
  let n24 := input.«io_in_perm_r».getLsbD 0
  let n21 := input.«io_in_perm_u».getLsbD 0
  let n18 := input.«io_in_perm_v».getLsbD 0
  let n23 := input.«io_in_perm_w».getLsbD 0
  let n22 := input.«io_in_perm_x».getLsbD 0
  let n36 := !n14
  let n37 := !n4
  let n38 := !n3
  let n39 := !n6
  let n40 := !n2
  let n50 := !n29
  let n52 := !n30
  let n57 := !n28
  let n58 := !n27
  let n60 := n10 && n29
  let n72 := n9 && n22
  let n81 := n24 || n23
  let n87 := !n8
  let n92 := !n20
  let n93 := !n19
  let n102 := n13 && n14
  let n147 := !n17
  let n150 := !n16
  let n155 := !n18
  let n161 := !n21
  let n169 := n2 || n3
  let n173 := n6 || n7
  let n145 := n13 || n36
  let n171 := n2 || n38
  let n172 := n39 || n7
  let n170 := n40 || n3
  let n51 := n50 || n25
  let n53 := n52 || n25
  let n59 := n57 || n58
  let n61 := n31 || n60
  let n73 := n24 || n72
  let n82 := n81 || n22
  let n88 := n87 || n11
  let n94 := n92 || n93
  let n154 := n155 && n150
  let n111 := !n169
  let n160 := !n173
  let n78 := n12 && n145
  let n98 := n145 && n17
  let n101 := !n145
  let n106 := !n171
  let n159 := !n172
  let n95 := !n170
  let n162 := n170 || n37
  let n184 := if n5 then n29 else n61
  let n143 := if n5 then n22 else n73
  let n151 := !n82
  let n152 := n154 && n147
  let n89 := n160 && n161
  let n103 := n101 || n102
  let n42 := n92 && n106
  let n47 := n51 && n106
  let n48 := n57 && n106
  let n158 := n159 && n21
  let n96 := !n162
  let n134 := n111 && n162
  let n65 := !n184
  let n149 := n151 && n18
  let n153 := n152 && n145
  let n79 := n12 && n103
  let n99 := n103 && n26
  let n49 := n47 || n48
  let n90 := n158 && n88
  let n97 := n95 || n96
  let n63 := n57 && n134
  let n75 := n92 && n134
  let n66 := n65 || n25
  let n146 := n149 && n150
  let n116 := !n153
  let n80 := n78 || n79
  let n100 := n98 || n99
  let n130 := n49 && n79
  let n91 := n89 || n90
  let n45 := n94 && n97
  let n54 := n53 && n97
  let n55 := n59 && n97
  let n62 := n66 && n134
  let n148 := n146 && n147
  let n104 := n100 && n106
  let n107 := n100 && n95
  let n109 := n100 && n111
  let n118 := !n100
  let n142 := !n91
  let n56 := n54 || n55
  let n64 := n62 || n63
  let n113 := !n148
  let n105 := n104 && n80
  let n108 := n107 && n80
  let n110 := n109 && n80
  let n127 := n130 && n118
  let n144 := n142 && n143
  let n156 := n142 && n22
  let n157 := n142 && n23
  let n133 := n56 && n79
  let n137 := n64 && n79
  let n163 := n110 || n108
  let n76 := !n144
  let n83 := !n156
  let n85 := !n157
  let n131 := n133 && n118
  let n135 := n137 && n118
  let n164 := n163 || n105
  let n77 := n76 || n16
  let n84 := n83 || n16
  let n86 := n85 || n16
  let n74 := n77 && n134
  let n41 := n84 && n106
  let n44 := n86 && n97
  let n71 := n74 || n75
  let n43 := n41 || n42
  let n46 := n44 || n45
  let n70 := n71 || n44
  let n126 := n71 && n78
  let n117 := n43 && n78
  let n122 := n46 && n78
  let n69 := n70 || n45
  let n125 := n126 && n118
  let n115 := n117 && n118
  let n121 := n122 && n118
  let n67 := n69 || n41
  let n123 := n125 && n116
  let n112 := n115 && n116
  let n119 := n121 && n116
  let n68 := n67 || n42
  let n124 := n123 && n113
  let n114 := n112 && n113
  let n120 := n119 && n113
  let n141 := n68 && n78
  let n167 := n124 || n120
  let n140 := n141 && n118
  let n168 := n167 || n114
  let n138 := n140 && n116
  let n183 := n164 || n168
  let n139 := n138 && n113
  let n128 := !n139
  let n129 := n127 && n128
  let n132 := n131 && n128
  let n136 := n135 && n128
  let n165 := n136 || n132
  let n166 := n165 || n129
  let n174 := n168 && n166
  let n178 := n183 || n166
  let n181 := n168 || n166
  let n175 := !n174
  let n179 := !n178
  let n176 := n164 && n181
  let n182 := n12 || n179
  let n177 := !n176
  let n180 := n177 && n175
  let ev_p0_goal_exclusive := if true && !n180 then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_bare := if true && !n182 then RTL2Lean.Event.failed else .quiet
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{  }, #[ev_p0_goal_exclusive, ev_p1_goal_bare], #[true, true]⟩)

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

def p0_goal_exclusive_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_exclusive_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_exclusive_holds f
def p0_goal_exclusive_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_exclusive_holds (frameAt s inputs n)

def p1_goal_bare_holds (frame : Frame) : Prop := frame.events[1]! ≠ .failed
def p1_goal_bare_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p1_goal_bare_holds f
def p1_goal_bare_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p1_goal_bare_holds (frameAt s inputs n)

end Model
