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
  «io_out_excp_af_instr» : BitVec 1
  «io_out_excp_af_ld» : BitVec 1
  «io_out_excp_af_st» : BitVec 1
  «io_out_excp_gpf_instr» : BitVec 1
  «io_out_excp_gpf_ld» : BitVec 1
  «io_out_excp_gpf_st» : BitVec 1
  «io_out_excp_isHyper» : BitVec 1
  «io_out_excp_pf_instr» : BitVec 1
  «io_out_excp_pf_ld» : BitVec 1
  «io_out_excp_pf_st» : BitVec 1
  «io_out_isForVSnonLeafPTE» : BitVec 1
  «io_out_pbmt» : BitVec 2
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
  let n48 := !n14
  let n49 := !n2
  let n50 := !n4
  let n51 := !n3
  let n52 := !n6
  let n62 := !n29
  let n64 := !n30
  let n69 := !n28
  let n70 := !n27
  let n72 := n10 && n29
  let n84 := n9 && n22
  let n93 := n24 || n23
  let n99 := !n8
  let n104 := !n20
  let n105 := !n19
  let n114 := n13 && n14
  let n152 := !n17
  let n154 := !n16
  let n158 := !n18
  let n164 := !n21
  let n166 := n32 || n33
  let n167 := n2 || n3
  let n171 := n6 || n7
  let n150 := n13 || n48
  let n168 := n49 || n3
  let n170 := n2 || n51
  let n169 := n52 || n7
  let n63 := n62 || n25
  let n65 := n64 || n25
  let n71 := n69 || n70
  let n73 := n31 || n72
  let n85 := n24 || n84
  let n94 := n93 || n22
  let n100 := n99 || n11
  let n106 := n104 || n105
  let n157 := n158 && n154
  let n172 := if n166 then n32 else n34
  let n174 := if n166 then n33 else n35
  let n122 := !n167
  let n163 := !n171
  let n90 := n12 && n150
  let n110 := n150 && n17
  let n113 := !n150
  let n107 := !n168
  let n165 := n168 || n50
  let n119 := !n170
  let n162 := !n169
  let n178 := if n5 then n29 else n73
  let n148 := if n5 then n22 else n85
  let n155 := !n94
  let n156 := n157 && n152
  let n173 := if n13 then n172 else n34
  let n175 := if n13 then n174 else n35
  let n101 := n163 && n164
  let n115 := n113 || n114
  let n108 := !n165
  let n140 := n122 && n165
  let n54 := n104 && n119
  let n59 := n63 && n119
  let n60 := n69 && n119
  let n161 := n162 && n21
  let n77 := !n178
  let n153 := n155 && n18
  let n117 := n156 && n150
  let n176 := if n14 then n173 else n32
  let n177 := if n14 then n175 else n33
  let n91 := n12 && n115
  let n111 := n115 && n26
  let n109 := n107 || n108
  let n75 := n69 && n140
  let n87 := n104 && n140
  let n61 := n59 || n60
  let n102 := n161 && n100
  let n78 := n77 || n25
  let n151 := n153 && n154
  let n126 := !n117
  let n46 := if n12 then n176 else false
  let n47 := if n12 then n177 else false
  let n92 := n90 || n91
  let n112 := n110 || n111
  let n57 := n106 && n109
  let n66 := n65 && n109
  let n67 := n71 && n109
  let n137 := n61 && n91
  let n103 := n101 || n102
  let n74 := n78 && n140
  let n116 := n151 && n152
  let n118 := n112 && n119
  let n120 := n112 && n107
  let n121 := n112 && n122
  let n128 := !n112
  let n68 := n66 || n67
  let n147 := !n103
  let n76 := n74 || n75
  let n45 := n116 || n117
  let n124 := !n116
  let n44 := n118 && n92
  let n43 := n120 && n92
  let n42 := n121 && n92
  let n135 := n137 && n128
  let n139 := n68 && n91
  let n149 := n147 && n148
  let n159 := n147 && n22
  let n160 := n147 && n23
  let n142 := n76 && n91
  let n138 := n139 && n128
  let n88 := !n149
  let n95 := !n159
  let n97 := !n160
  let n141 := n142 && n128
  let n89 := n88 || n16
  let n96 := n95 || n16
  let n98 := n97 || n16
  let n86 := n89 && n140
  let n53 := n96 && n119
  let n56 := n98 && n109
  let n83 := n86 || n87
  let n55 := n53 || n54
  let n58 := n56 || n57
  let n82 := n83 || n56
  let n134 := n83 && n90
  let n127 := n55 && n90
  let n131 := n58 && n90
  let n81 := n82 || n57
  let n133 := n134 && n128
  let n125 := n127 && n128
  let n130 := n131 && n128
  let n79 := n81 || n53
  let n132 := n133 && n126
  let n123 := n125 && n126
  let n129 := n130 && n126
  let n80 := n79 || n54
  let n39 := n132 && n124
  let n41 := n123 && n124
  let n40 := n129 && n124
  let n146 := n80 && n90
  let n145 := n146 && n128
  let n143 := n145 && n126
  let n144 := n143 && n124
  let n136 := !n144
  let n36 := n141 && n136
  let n37 := n138 && n136
  let n38 := n135 && n136
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{ «io_out_excp_af_instr» := BitVec.ofNat _ (RTL2Lean.pack [n44]), «io_out_excp_af_ld» := BitVec.ofNat _ (RTL2Lean.pack [n42]), «io_out_excp_af_st» := BitVec.ofNat _ (RTL2Lean.pack [n43]), «io_out_excp_gpf_instr» := BitVec.ofNat _ (RTL2Lean.pack [n38]), «io_out_excp_gpf_ld» := BitVec.ofNat _ (RTL2Lean.pack [n36]), «io_out_excp_gpf_st» := BitVec.ofNat _ (RTL2Lean.pack [n37]), «io_out_excp_isHyper» := BitVec.ofNat _ (RTL2Lean.pack [n15]), «io_out_excp_pf_instr» := BitVec.ofNat _ (RTL2Lean.pack [n41]), «io_out_excp_pf_ld» := BitVec.ofNat _ (RTL2Lean.pack [n39]), «io_out_excp_pf_st» := BitVec.ofNat _ (RTL2Lean.pack [n40]), «io_out_isForVSnonLeafPTE» := BitVec.ofNat _ (RTL2Lean.pack [n45]), «io_out_pbmt» := BitVec.ofNat _ (RTL2Lean.pack [n46, n47]) }, #[], #[]⟩)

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
