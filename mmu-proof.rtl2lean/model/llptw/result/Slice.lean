import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «entries_0_af» : BitVec 1
  «entries_0_cf» : BitVec 1
  «entries_1_af» : BitVec 1
  «entries_1_cf» : BitVec 1
  «entries_2_af» : BitVec 1
  «entries_2_cf» : BitVec 1
  «entries_3_af» : BitVec 1
  «entries_3_cf» : BitVec 1
  «entries_4_af» : BitVec 1
  «entries_4_cf» : BitVec 1
  «entries_5_af» : BitVec 1
  «entries_5_cf» : BitVec 1
  «io_csr_mbmc_BME» : BitVec 1
  «io_csr_mbmc_CMODE» : BitVec 1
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
  let n28 := input.«entries_0_af».getLsbD 0
  let n29 := input.«entries_0_cf».getLsbD 0
  let n30 := input.«entries_1_af».getLsbD 0
  let n31 := input.«entries_1_cf».getLsbD 0
  let n32 := input.«entries_2_af».getLsbD 0
  let n33 := input.«entries_2_cf».getLsbD 0
  let n34 := input.«entries_3_af».getLsbD 0
  let n35 := input.«entries_3_cf».getLsbD 0
  let n36 := input.«entries_4_af».getLsbD 0
  let n37 := input.«entries_4_cf».getLsbD 0
  let n38 := input.«entries_5_af».getLsbD 0
  let n39 := input.«entries_5_cf».getLsbD 0
  let n26 := input.«io_csr_mbmc_BME».getLsbD 0
  let n27 := input.«io_csr_mbmc_CMODE».getLsbD 0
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
  let n40 := !n8
  let n41 := !n7
  let n42 := !n12
  let n43 := !n11
  let n44 := !n16
  let n45 := !n15
  let n46 := !n20
  let n47 := !n19
  let n48 := !n24
  let n49 := !n23
  let n50 := !n4
  let n51 := !n3
  let n74 := !n27
  let n129 := n37 && n26
  let n134 := n35 && n26
  let n139 := n33 && n26
  let n141 := n31 && n26
  let n142 := n29 && n26
  let n144 := n39 && n26
  let n82 := n40 || n9
  let n81 := n6 || n41
  let n79 := n42 || n13
  let n78 := n10 || n43
  let n87 := n44 || n17
  let n86 := n14 || n45
  let n85 := n46 || n21
  let n84 := n18 || n47
  let n89 := n48 || n25
  let n88 := n22 || n49
  let n76 := n50 || n5
  let n75 := n2 || n51
  let n72 := n26 && n74
  let n112 := n129 && n74
  let n114 := n134 && n74
  let n116 := n139 && n74
  let n118 := n141 && n74
  let n120 := n142 && n74
  let n122 := n144 && n74
  let n83 := n81 || n82
  let n80 := n78 || n79
  let n92 := n86 || n87
  let n91 := n84 || n85
  let n90 := n88 || n89
  let n77 := n75 || n76
  let n60 := n36 || n112
  let n62 := n34 || n114
  let n64 := n32 || n116
  let n66 := n30 || n118
  let n68 := n28 || n120
  let n70 := n38 || n122
  let n52 := !n83
  let n53 := !n80
  let n137 := !n92
  let n105 := !n91
  let n158 := if n92 then n91 else true
  let n103 := !n90
  let n58 := !n77
  let n160 := if n77 then n83 else false
  let n99 := n52 && n77
  let n159 := if n77 then n52 else false
  let n54 := n52 || n53
  let n140 := n53 && n77
  let n136 := n137 && n77
  let n132 := n105 && n77
  let n126 := n103 && n77
  let n100 := !n99
  let n59 := n58 || n54
  let n97 := n140 && n83
  let n135 := n136 && n83
  let n131 := n132 && n83
  let n125 := n126 && n83
  let n147 := if n59 then false else n92
  let n148 := if n59 then n159 else n158
  let n152 := if n59 then n160 else n137
  let n98 := !n97
  let n95 := n135 && n80
  let n130 := n131 && n80
  let n124 := n125 && n80
  let n149 := if n148 then n30 else n28
  let n150 := if n148 then n34 else n32
  let n151 := if n148 then n38 else n36
  let n155 := if n148 then n31 else n29
  let n156 := if n148 then n35 else n33
  let n157 := if n148 then n39 else n37
  let n96 := !n95
  let n93 := n130 && n92
  let n123 := n124 && n92
  let n145 := if n152 then n150 else n149
  let n146 := if n152 then n28 else n151
  let n153 := if n152 then n156 else n155
  let n154 := if n152 then n29 else n157
  let n94 := !n93
  let n101 := n123 && n91
  let n56 := if n147 then n146 else n145
  let n73 := if n147 then n154 else n153
  let n102 := !n101
  let n55 := n72 && n73
  let n57 := n55 || n56
  let n61 := n57 != n60
  let n63 := n57 != n62
  let n65 := n57 != n64
  let n67 := n57 != n66
  let n69 := n57 != n68
  let n71 := n57 != n70
  let n104 := !n61
  let n106 := !n63
  let n107 := !n65
  let n108 := !n67
  let n109 := !n69
  let n110 := !n71
  let n111 := n94 || n104
  let n113 := n96 || n106
  let n115 := n98 || n107
  let n117 := n100 || n108
  let n119 := n77 || n109
  let n121 := n102 || n110
  let n138 := n119 && n117
  let n133 := n138 && n115
  let n127 := n133 && n113
  let n128 := n127 && n111
  let n143 := n128 && n121
  let ev_p0_goal_af := if true && !n143 then RTL2Lean.Event.failed else .quiet
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{  }, #[ev_p0_goal_af], #[true]⟩)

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

def p0_goal_af_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_af_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_af_holds f
def p0_goal_af_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_af_holds (frameAt s inputs n)

end Model
