import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «u» : BitVec 18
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
  let n2 := input.«u».getLsbD 0
  let n3 := input.«u».getLsbD 1
  let n4 := input.«u».getLsbD 2
  let n5 := input.«u».getLsbD 3
  let n6 := input.«u».getLsbD 4
  let n7 := input.«u».getLsbD 5
  let n8 := input.«u».getLsbD 6
  let n9 := input.«u».getLsbD 7
  let n10 := input.«u».getLsbD 8
  let n11 := input.«u».getLsbD 9
  let n12 := input.«u».getLsbD 10
  let n13 := input.«u».getLsbD 11
  let n14 := input.«u».getLsbD 12
  let n15 := input.«u».getLsbD 13
  let n16 := input.«u».getLsbD 14
  let n17 := input.«u».getLsbD 15
  let n18 := input.«u».getLsbD 16
  let n19 := input.«u».getLsbD 17
  let n20 := !n3
  let n21 := !n2
  let n22 := !n4
  let n51 := !n7
  let n62 := n18 || n19
  let n96 := n2 && n3
  let n97 := n2 || n3
  let n107 := !n14
  let n108 := !n15
  let n125 := !n18
  let n126 := !n16
  let n149 := n18 && n15
  let n169 := n18 && n13
  let n174 := n18 && n12
  let n177 := n18 && n14
  let n178 := n18 && n11
  let n180 := n17 || n6
  let n189 := if n18 then n15 else false
  let n193 := if n18 then n13 else false
  let n202 := if n17 then true else n6
  let n209 := if n18 then n11 else false
  let n219 := if n18 then n12 else false
  let n224 := if n18 then n14 else false
  let n98 := n2 || n20
  let n92 := n21 || n3
  let n94 := n21 || n20
  let n26 := n6 && n51
  let n32 := n96 && n4
  let n49 := !n97
  let n101 := n97 || n22
  let n102 := n97 || n4
  let n143 := n108 || n107
  let n150 := n125 && n19
  let n171 := n126 && n180
  let n190 := if n18 then n189 else false
  let n194 := if n18 then n193 else false
  let n210 := if n18 then n209 else false
  let n220 := if n18 then n219 else false
  let n225 := if n18 then n224 else false
  let n31 := !n98
  let n99 := n98 || n4
  let n100 := n98 || n22
  let n41 := !n92
  let n60 := n92 || n22
  let n93 := n92 || n4
  let n95 := n94 || n22
  let n27 := n10 || n26
  let n37 := n9 || n26
  let n44 := n8 || n26
  let n50 := n49 || n32
  let n56 := !n101
  let n106 := !n102
  let n65 := n177 || n150
  let n109 := n149 || n150
  let n111 := n169 || n150
  let n113 := n174 || n150
  let n115 := n178 || n150
  let n191 := if n18 then n190 else false
  let n195 := if n18 then n194 else false
  let n211 := if n18 then n210 else false
  let n221 := if n18 then n220 else false
  let n226 := if n18 then n225 else false
  let n33 := n31 || n32
  let n141 := !n99
  let n140 := !n100
  let n42 := !n60
  let n103 := !n93
  let n105 := !n95
  let n170 := n16 && n27
  let n198 := if n16 then n27 else n6
  let n175 := n16 && n37
  let n204 := if n16 then n37 else n6
  let n179 := n16 && n44
  let n214 := if n16 then n44 else n6
  let n58 := n50 && n60
  let n181 := n106 || n56
  let n173 := n60 || n65
  let n176 := n101 || n65
  let n68 := !n109
  let n70 := !n111
  let n72 := !n113
  let n74 := !n115
  let n192 := if n18 then n191 else false
  let n196 := if n18 then n195 else false
  let n212 := if n18 then n211 else false
  let n222 := if n18 then n221 else false
  let n227 := if n18 then n226 else false
  let n172 := n141 || n140
  let n43 := n41 || n42
  let n84 := n103 || n42
  let n110 := n170 || n171
  let n199 := if n16 then n198 else n6
  let n112 := n175 || n171
  let n205 := if n16 then n204 else n6
  let n114 := n179 || n171
  let n215 := if n16 then n214 else n6
  let n86 := n181 || n105
  let n157 := n99 || n70
  let n159 := n93 || n72
  let n161 := n102 || n74
  let n182 := if n18 then n192 else n19
  let n197 := if n18 then n196 else n19
  let n213 := if n18 then n212 else n19
  let n223 := if n18 then n222 else n19
  let n64 := if n18 then n227 else n19
  let n82 := n172 || n105
  let n76 := !n110
  let n119 := n110 && n111
  let n200 := if n16 then n199 else n6
  let n78 := !n112
  let n187 := n112 && n113
  let n206 := if n16 then n205 else n6
  let n80 := !n114
  let n188 := n114 && n115
  let n216 := if n16 then n215 else n6
  let n67 := !n182
  let n52 := !n197
  let n57 := !n213
  let n35 := !n223
  let n34 := !n64
  let n61 := n64 && n182
  let n66 := n64 != n65
  let n151 := n99 || n76
  let n120 := !n119
  let n201 := if n16 then n200 else n6
  let n153 := n93 || n78
  let n121 := n187 && n173
  let n207 := if n16 then n206 else n6
  let n155 := n102 || n80
  let n123 := n188 && n176
  let n217 := if n16 then n216 else n6
  let n69 := n67 != n68
  let n29 := n33 && n52
  let n48 := n50 && n57
  let n54 := n41 && n35
  let n36 := n34 || n35
  let n46 := n56 && n34
  let n63 := n61 != n62
  let n128 := !n66
  let n88 := n82 && n120
  let n203 := if n16 then n201 else n202
  let n122 := !n121
  let n208 := if n16 then n207 else n202
  let n124 := !n123
  let n218 := if n16 then n217 else n202
  let n129 := !n69
  let n39 := if n60 then n54 else n36
  let n127 := !n63
  let n53 := !n203
  let n90 := n84 && n122
  let n55 := !n208
  let n24 := n86 && n124
  let n59 := !n218
  let n144 := n143 || n127
  let n28 := n33 && n53
  let n38 := n43 && n55
  let n47 := n58 && n59
  let n30 := n28 || n29
  let n40 := n38 || n39
  let n45 := n47 || n48
  let n71 := n30 != n70
  let n77 := n30 != n76
  let n83 := n30 != n82
  let n89 := n30 != n88
  let n116 := !n30
  let n73 := n40 != n72
  let n79 := n40 != n78
  let n85 := n40 != n84
  let n91 := n40 != n90
  let n117 := !n40
  let n147 := n60 || n40
  let n23 := n45 || n46
  let n130 := !n71
  let n133 := !n77
  let n136 := !n83
  let n139 := !n89
  let n163 := n116 || n82
  let n131 := !n73
  let n134 := !n79
  let n137 := !n85
  let n142 := !n91
  let n165 := n117 || n84
  let n25 := n23 != n24
  let n75 := n23 != n74
  let n81 := n23 != n80
  let n87 := n23 != n86
  let n118 := !n23
  let n148 := n101 || n23
  let n152 := n151 || n130
  let n158 := n157 || n133
  let n164 := n62 || n136
  let n154 := n153 || n131
  let n160 := n159 || n134
  let n166 := n62 || n137
  let n104 := !n25
  let n132 := !n75
  let n135 := !n81
  let n138 := !n87
  let n167 := n118 || n86
  let n145 := n148 && n147
  let n184 := n164 && n163
  let n185 := n166 && n165
  let n156 := n155 || n132
  let n162 := n161 || n135
  let n168 := n62 || n138
  let n146 := n64 || n145
  let n186 := n168 && n167
  let n183 := n128 && n146
  let ev_p0_goal_fault0 := if true && !n104 then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_fault1 := if true && !n142 then RTL2Lean.Event.failed else .quiet
  let ev_p2_goal_fault2 := if true && !n139 then RTL2Lean.Event.failed else .quiet
  let ev_p3_goal_class0 := if true && !n186 then RTL2Lean.Event.failed else .quiet
  let ev_p4_goal_class1 := if true && !n185 then RTL2Lean.Event.failed else .quiet
  let ev_p5_goal_class2 := if true && !n184 then RTL2Lean.Event.failed else .quiet
  let ev_p6_goal_pmp0 := if true && !n162 then RTL2Lean.Event.failed else .quiet
  let ev_p7_goal_pmp1 := if true && !n160 then RTL2Lean.Event.failed else .quiet
  let ev_p8_goal_pmp2 := if true && !n158 then RTL2Lean.Event.failed else .quiet
  let ev_p9_goal_pma0 := if true && !n156 then RTL2Lean.Event.failed else .quiet
  let ev_p10_goal_pma1 := if true && !n154 then RTL2Lean.Event.failed else .quiet
  let ev_p11_goal_pma2 := if true && !n152 then RTL2Lean.Event.failed else .quiet
  let ev_p12_goal_cache := if true && !n129 then RTL2Lean.Event.failed else .quiet
  let ev_p13_goal_atom := if true && !n183 then RTL2Lean.Event.failed else .quiet
  let ev_p14_goal_match := if true && !n144 then RTL2Lean.Event.failed else .quiet
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{  }, #[ev_p0_goal_fault0, ev_p1_goal_fault1, ev_p2_goal_fault2, ev_p3_goal_class0, ev_p4_goal_class1, ev_p5_goal_class2, ev_p6_goal_pmp0, ev_p7_goal_pmp1, ev_p8_goal_pmp2, ev_p9_goal_pma0, ev_p10_goal_pma1, ev_p11_goal_pma2, ev_p12_goal_cache, ev_p13_goal_atom, ev_p14_goal_match], #[true, true, true, true, true, true, true, true, true, true, true, true, true, true, true]⟩)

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

def p0_goal_fault0_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_fault0_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_fault0_holds f
def p0_goal_fault0_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_fault0_holds (frameAt s inputs n)

def p1_goal_fault1_holds (frame : Frame) : Prop := frame.events[1]! ≠ .failed
def p1_goal_fault1_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p1_goal_fault1_holds f
def p1_goal_fault1_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p1_goal_fault1_holds (frameAt s inputs n)

def p2_goal_fault2_holds (frame : Frame) : Prop := frame.events[2]! ≠ .failed
def p2_goal_fault2_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p2_goal_fault2_holds f
def p2_goal_fault2_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p2_goal_fault2_holds (frameAt s inputs n)

def p3_goal_class0_holds (frame : Frame) : Prop := frame.events[3]! ≠ .failed
def p3_goal_class0_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p3_goal_class0_holds f
def p3_goal_class0_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p3_goal_class0_holds (frameAt s inputs n)

def p4_goal_class1_holds (frame : Frame) : Prop := frame.events[4]! ≠ .failed
def p4_goal_class1_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p4_goal_class1_holds f
def p4_goal_class1_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p4_goal_class1_holds (frameAt s inputs n)

def p5_goal_class2_holds (frame : Frame) : Prop := frame.events[5]! ≠ .failed
def p5_goal_class2_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p5_goal_class2_holds f
def p5_goal_class2_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p5_goal_class2_holds (frameAt s inputs n)

def p6_goal_pmp0_holds (frame : Frame) : Prop := frame.events[6]! ≠ .failed
def p6_goal_pmp0_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p6_goal_pmp0_holds f
def p6_goal_pmp0_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p6_goal_pmp0_holds (frameAt s inputs n)

def p7_goal_pmp1_holds (frame : Frame) : Prop := frame.events[7]! ≠ .failed
def p7_goal_pmp1_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p7_goal_pmp1_holds f
def p7_goal_pmp1_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p7_goal_pmp1_holds (frameAt s inputs n)

def p8_goal_pmp2_holds (frame : Frame) : Prop := frame.events[8]! ≠ .failed
def p8_goal_pmp2_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p8_goal_pmp2_holds f
def p8_goal_pmp2_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p8_goal_pmp2_holds (frameAt s inputs n)

def p9_goal_pma0_holds (frame : Frame) : Prop := frame.events[9]! ≠ .failed
def p9_goal_pma0_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p9_goal_pma0_holds f
def p9_goal_pma0_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p9_goal_pma0_holds (frameAt s inputs n)

def p10_goal_pma1_holds (frame : Frame) : Prop := frame.events[10]! ≠ .failed
def p10_goal_pma1_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p10_goal_pma1_holds f
def p10_goal_pma1_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p10_goal_pma1_holds (frameAt s inputs n)

def p11_goal_pma2_holds (frame : Frame) : Prop := frame.events[11]! ≠ .failed
def p11_goal_pma2_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p11_goal_pma2_holds f
def p11_goal_pma2_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p11_goal_pma2_holds (frameAt s inputs n)

def p12_goal_cache_holds (frame : Frame) : Prop := frame.events[12]! ≠ .failed
def p12_goal_cache_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p12_goal_cache_holds f
def p12_goal_cache_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p12_goal_cache_holds (frameAt s inputs n)

def p13_goal_atom_holds (frame : Frame) : Prop := frame.events[13]! ≠ .failed
def p13_goal_atom_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p13_goal_atom_holds f
def p13_goal_atom_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p13_goal_atom_holds (frameAt s inputs n)

def p14_goal_match_holds (frame : Frame) : Prop := frame.events[14]! ≠ .failed
def p14_goal_match_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p14_goal_match_holds f
def p14_goal_match_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p14_goal_match_holds (frameAt s inputs n)

end Model
