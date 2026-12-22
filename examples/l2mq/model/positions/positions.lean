import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «cmd» : BitVec 8
  «payload» : BitVec 43
  deriving Repr, Inhabited

structure Outputs where
  «ready» : BitVec 1
  «valid» : BitVec 1
  deriving Repr, Inhabited

structure State where
  regs : BitVec 13

structure Frame where
  outputs : Outputs
  events : Array RTL2Lean.Event
  enabledAssertions : Array Bool
  deriving Repr, Inhabited

def initialState (unconstrained : BitVec 13 := 0) : State :=
  { regs := unconstrained }

def init (state : State) : Prop :=
  True

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
private def evaluate (clockEdge : Bool) (state : State) (input : Inputs) : State × Frame :=
  let n3 := input.«cmd».getLsbD 0
  let n4 := input.«cmd».getLsbD 1
  let n5 := input.«cmd».getLsbD 2
  let n6 := input.«cmd».getLsbD 3
  let n7 := input.«cmd».getLsbD 4
  let n8 := input.«cmd».getLsbD 5
  let n9 := input.«cmd».getLsbD 6
  let n10 := input.«cmd».getLsbD 7
  let n11 := input.«payload».getLsbD 0
  let n12 := input.«payload».getLsbD 1
  let n13 := input.«payload».getLsbD 2
  let n14 := input.«payload».getLsbD 3
  let n15 := input.«payload».getLsbD 4
  let n16 := input.«payload».getLsbD 5
  let n17 := input.«payload».getLsbD 6
  let n18 := input.«payload».getLsbD 7
  let n19 := input.«payload».getLsbD 8
  let n20 := input.«payload».getLsbD 9
  let n21 := input.«payload».getLsbD 10
  let n22 := input.«payload».getLsbD 11
  let n23 := input.«payload».getLsbD 12
  let n24 := input.«payload».getLsbD 13
  let n25 := input.«payload».getLsbD 14
  let n26 := input.«payload».getLsbD 15
  let n27 := input.«payload».getLsbD 16
  let n28 := input.«payload».getLsbD 17
  let n29 := input.«payload».getLsbD 18
  let n30 := input.«payload».getLsbD 19
  let n31 := input.«payload».getLsbD 20
  let n32 := input.«payload».getLsbD 21
  let n33 := input.«payload».getLsbD 22
  let n34 := input.«payload».getLsbD 23
  let n35 := input.«payload».getLsbD 24
  let n36 := input.«payload».getLsbD 25
  let n37 := input.«payload».getLsbD 26
  let n38 := input.«payload».getLsbD 27
  let n39 := input.«payload».getLsbD 28
  let n40 := input.«payload».getLsbD 29
  let n41 := input.«payload».getLsbD 30
  let n42 := input.«payload».getLsbD 31
  let n43 := input.«payload».getLsbD 32
  let n44 := input.«payload».getLsbD 33
  let n45 := input.«payload».getLsbD 34
  let n46 := input.«payload».getLsbD 35
  let n47 := input.«payload».getLsbD 36
  let n48 := input.«payload».getLsbD 37
  let n49 := input.«payload».getLsbD 38
  let n50 := input.«payload».getLsbD 39
  let n51 := input.«payload».getLsbD 40
  let n52 := input.«payload».getLsbD 41
  let n53 := input.«payload».getLsbD 42
  let n170 := state.regs.getLsbD 0
  let n172 := state.regs.getLsbD 1
  let n174 := state.regs.getLsbD 2
  let n176 := state.regs.getLsbD 3
  let n178 := state.regs.getLsbD 4
  let n180 := state.regs.getLsbD 5
  let n182 := state.regs.getLsbD 6
  let n184 := state.regs.getLsbD 7
  let n186 := state.regs.getLsbD 8
  let n188 := state.regs.getLsbD 9
  let n190 := state.regs.getLsbD 10
  let n192 := state.regs.getLsbD 11
  let n194 := state.regs.getLsbD 12
  let n57 := if n10 then false else n170
  let n59 := if n10 then false else n172
  let n61 := if n10 then false else n174
  let n63 := if n10 then false else n176
  let n65 := if n10 then false else n178
  let n67 := if n10 then false else n180
  let n69 := if n10 then false else n182
  let n71 := if n10 then false else n184
  let n73 := if n10 then false else n186
  let n75 := if n10 then false else n188
  let n77 := if n10 then false else n190
  let n79 := if n10 then false else n192
  let n81 := if n10 then false else n194
  let n108 := n3 || n4
  let n103 := !n57
  let n83 := !n59
  let n88 := !n61
  let n109 := n61 != n59
  let n110 := n61 && n59
  let n87 := !n63
  let n127 := n65 && n63
  let n89 := !n69
  let n82 := !n71
  let n93 := n71 != n59
  let n85 := !n73
  let n94 := n73 != n61
  let n118 := n73 != n71
  let n119 := n73 && n71
  let n84 := !n75
  let n95 := n75 != n63
  let n96 := n77 != n65
  let n128 := n77 && n75
  let n97 := n79 != n67
  let n86 := !n81
  let n98 := n81 != n69
  let n107 := n108 || n5
  let n129 := n83 || n88
  let n111 := n63 != n110
  let n112 := n63 && n110
  let n130 := n87 || n65
  let n114 := n127 && n110
  let n131 := n67 || n89
  let n134 := n82 || n85
  let n139 := n93 || n94
  let n120 := n75 != n119
  let n121 := n75 && n119
  let n135 := n84 || n77
  let n140 := n95 || n96
  let n123 := n128 && n119
  let n136 := n79 || n86
  let n141 := n97 || n98
  let n105 := n107 || n6
  let n113 := n65 != n112
  let n132 := n129 || n130
  let n115 := n67 != n114
  let n116 := n67 && n114
  let n122 := n77 != n121
  let n137 := n134 || n135
  let n142 := n139 || n140
  let n124 := n79 != n123
  let n125 := n79 && n123
  let n106 := n105 || n7
  let n133 := n132 || n131
  let n117 := n69 != n116
  let n138 := n137 || n136
  let n143 := n142 || n141
  let n126 := n81 != n125
  let n99 := !n106
  let n150 := if n133 then n83 else false
  let n151 := if n133 then n109 else false
  let n152 := if n133 then n111 else false
  let n153 := if n133 then n113 else false
  let n154 := if n133 then n115 else false
  let n155 := if n133 then n117 else false
  let n156 := if n138 then n82 else false
  let n157 := if n138 then n118 else false
  let n158 := if n138 then n120 else false
  let n159 := if n138 then n122 else false
  let n160 := if n138 then n124 else false
  let n101 := !n143
  let n161 := if n138 then n126 else false
  let n102 := n101 && n57
  let n104 := n101 && n103
  let n54 := !n102
  let n55 := !n104
  let n90 := n54 && n8
  let n91 := n9 && n55
  let n162 := if n90 then n156 else n71
  let n163 := if n90 then n157 else n73
  let n164 := if n90 then n158 else n75
  let n165 := if n90 then n159 else n77
  let n166 := if n90 then n160 else n79
  let n167 := if n90 then n161 else n81
  let n92 := n90 != n91
  let n144 := if n91 then n150 else n59
  let n145 := if n91 then n151 else n61
  let n146 := if n91 then n152 else n63
  let n147 := if n91 then n153 else n65
  let n148 := if n91 then n154 else n67
  let n149 := if n91 then n155 else n69
  let n70 := if n106 then false else n162
  let n72 := if n106 then false else n163
  let n74 := if n106 then false else n164
  let n76 := if n106 then false else n165
  let n78 := if n106 then false else n166
  let n80 := if n106 then false else n167
  let n100 := if n92 then n90 else n57
  let n58 := if n106 then false else n144
  let n60 := if n106 then false else n145
  let n62 := if n106 then false else n146
  let n64 := if n106 then false else n147
  let n66 := if n106 then false else n148
  let n68 := if n106 then false else n149
  let n185 := if n10 then false else n70
  let n187 := if n10 then false else n72
  let n189 := if n10 then false else n74
  let n191 := if n10 then false else n76
  let n193 := if n10 then false else n78
  let n195 := if n10 then false else n80
  let n56 := n99 && n100
  let n173 := if n10 then false else n58
  let n175 := if n10 then false else n60
  let n177 := if n10 then false else n62
  let n179 := if n10 then false else n64
  let n181 := if n10 then false else n66
  let n183 := if n10 then false else n68
  let n171 := if n10 then false else n56
  let next : State := { regs := if clockEdge then BitVec.ofNat _ (RTL2Lean.pack [n171, n173, n175, n177, n179, n181, n183, n185, n187, n189, n191, n193, n195]) else BitVec.ofNat _ (RTL2Lean.pack [n57, n59, n61, n63, n65, n67, n69, n71, n73, n75, n77, n79, n81]) }
  (next, ⟨{ «ready» := BitVec.ofNat _ (RTL2Lean.pack [n54]), «valid» := BitVec.ofNat _ (RTL2Lean.pack [n55]) }, #[], #[]⟩)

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

end Model
