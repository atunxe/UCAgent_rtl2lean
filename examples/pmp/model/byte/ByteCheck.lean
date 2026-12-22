import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «io_distribute_csr_w_bits_addr» : BitVec 12
  «io_distribute_csr_w_bits_data» : BitVec 64
  «io_distribute_csr_w_valid» : BitVec 1
  «reset» : BitVec 1
  deriving Repr, Inhabited

structure Outputs where
  «io_pmp_0_cfg_a» : BitVec 2
  «io_pmp_0_cfg_l» : BitVec 1
  «io_pmp_0_cfg_r» : BitVec 1
  «io_pmp_0_cfg_w» : BitVec 1
  «io_pmp_0_cfg_x» : BitVec 1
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
  let n5 := input.«io_distribute_csr_w_bits_addr».getLsbD 0
  let n6 := input.«io_distribute_csr_w_bits_addr».getLsbD 1
  let n7 := input.«io_distribute_csr_w_bits_addr».getLsbD 2
  let n8 := input.«io_distribute_csr_w_bits_addr».getLsbD 3
  let n9 := input.«io_distribute_csr_w_bits_addr».getLsbD 4
  let n10 := input.«io_distribute_csr_w_bits_addr».getLsbD 5
  let n11 := input.«io_distribute_csr_w_bits_addr».getLsbD 6
  let n12 := input.«io_distribute_csr_w_bits_addr».getLsbD 7
  let n13 := input.«io_distribute_csr_w_bits_addr».getLsbD 8
  let n14 := input.«io_distribute_csr_w_bits_addr».getLsbD 9
  let n15 := input.«io_distribute_csr_w_bits_addr».getLsbD 10
  let n16 := input.«io_distribute_csr_w_bits_addr».getLsbD 11
  let n17 := input.«io_distribute_csr_w_bits_data».getLsbD 0
  let n18 := input.«io_distribute_csr_w_bits_data».getLsbD 1
  let n19 := input.«io_distribute_csr_w_bits_data».getLsbD 2
  let n20 := input.«io_distribute_csr_w_bits_data».getLsbD 3
  let n21 := input.«io_distribute_csr_w_bits_data».getLsbD 4
  let n22 := input.«io_distribute_csr_w_bits_data».getLsbD 5
  let n23 := input.«io_distribute_csr_w_bits_data».getLsbD 6
  let n24 := input.«io_distribute_csr_w_bits_data».getLsbD 7
  let n25 := input.«io_distribute_csr_w_bits_data».getLsbD 8
  let n26 := input.«io_distribute_csr_w_bits_data».getLsbD 9
  let n27 := input.«io_distribute_csr_w_bits_data».getLsbD 10
  let n28 := input.«io_distribute_csr_w_bits_data».getLsbD 11
  let n29 := input.«io_distribute_csr_w_bits_data».getLsbD 12
  let n30 := input.«io_distribute_csr_w_bits_data».getLsbD 13
  let n31 := input.«io_distribute_csr_w_bits_data».getLsbD 14
  let n32 := input.«io_distribute_csr_w_bits_data».getLsbD 15
  let n33 := input.«io_distribute_csr_w_bits_data».getLsbD 16
  let n34 := input.«io_distribute_csr_w_bits_data».getLsbD 17
  let n35 := input.«io_distribute_csr_w_bits_data».getLsbD 18
  let n36 := input.«io_distribute_csr_w_bits_data».getLsbD 19
  let n37 := input.«io_distribute_csr_w_bits_data».getLsbD 20
  let n38 := input.«io_distribute_csr_w_bits_data».getLsbD 21
  let n39 := input.«io_distribute_csr_w_bits_data».getLsbD 22
  let n40 := input.«io_distribute_csr_w_bits_data».getLsbD 23
  let n41 := input.«io_distribute_csr_w_bits_data».getLsbD 24
  let n42 := input.«io_distribute_csr_w_bits_data».getLsbD 25
  let n43 := input.«io_distribute_csr_w_bits_data».getLsbD 26
  let n44 := input.«io_distribute_csr_w_bits_data».getLsbD 27
  let n45 := input.«io_distribute_csr_w_bits_data».getLsbD 28
  let n46 := input.«io_distribute_csr_w_bits_data».getLsbD 29
  let n47 := input.«io_distribute_csr_w_bits_data».getLsbD 30
  let n48 := input.«io_distribute_csr_w_bits_data».getLsbD 31
  let n49 := input.«io_distribute_csr_w_bits_data».getLsbD 32
  let n50 := input.«io_distribute_csr_w_bits_data».getLsbD 33
  let n51 := input.«io_distribute_csr_w_bits_data».getLsbD 34
  let n52 := input.«io_distribute_csr_w_bits_data».getLsbD 35
  let n53 := input.«io_distribute_csr_w_bits_data».getLsbD 36
  let n54 := input.«io_distribute_csr_w_bits_data».getLsbD 37
  let n55 := input.«io_distribute_csr_w_bits_data».getLsbD 38
  let n56 := input.«io_distribute_csr_w_bits_data».getLsbD 39
  let n57 := input.«io_distribute_csr_w_bits_data».getLsbD 40
  let n58 := input.«io_distribute_csr_w_bits_data».getLsbD 41
  let n59 := input.«io_distribute_csr_w_bits_data».getLsbD 42
  let n60 := input.«io_distribute_csr_w_bits_data».getLsbD 43
  let n61 := input.«io_distribute_csr_w_bits_data».getLsbD 44
  let n62 := input.«io_distribute_csr_w_bits_data».getLsbD 45
  let n63 := input.«io_distribute_csr_w_bits_data».getLsbD 46
  let n64 := input.«io_distribute_csr_w_bits_data».getLsbD 47
  let n65 := input.«io_distribute_csr_w_bits_data».getLsbD 48
  let n66 := input.«io_distribute_csr_w_bits_data».getLsbD 49
  let n67 := input.«io_distribute_csr_w_bits_data».getLsbD 50
  let n68 := input.«io_distribute_csr_w_bits_data».getLsbD 51
  let n69 := input.«io_distribute_csr_w_bits_data».getLsbD 52
  let n70 := input.«io_distribute_csr_w_bits_data».getLsbD 53
  let n71 := input.«io_distribute_csr_w_bits_data».getLsbD 54
  let n72 := input.«io_distribute_csr_w_bits_data».getLsbD 55
  let n73 := input.«io_distribute_csr_w_bits_data».getLsbD 56
  let n74 := input.«io_distribute_csr_w_bits_data».getLsbD 57
  let n75 := input.«io_distribute_csr_w_bits_data».getLsbD 58
  let n76 := input.«io_distribute_csr_w_bits_data».getLsbD 59
  let n77 := input.«io_distribute_csr_w_bits_data».getLsbD 60
  let n78 := input.«io_distribute_csr_w_bits_data».getLsbD 61
  let n79 := input.«io_distribute_csr_w_bits_data».getLsbD 62
  let n80 := input.«io_distribute_csr_w_bits_data».getLsbD 63
  let n4 := input.«io_distribute_csr_w_valid».getLsbD 0
  let n3 := input.«reset».getLsbD 0
  let n96 := state.regs.getLsbD 0
  let n98 := state.regs.getLsbD 1
  let n100 := state.regs.getLsbD 2
  let n102 := state.regs.getLsbD 3
  let n104 := state.regs.getLsbD 4
  let n106 := state.regs.getLsbD 5
  let n363 := state.regs.getLsbD 6
  let n365 := state.regs.getLsbD 7
  let n367 := state.regs.getLsbD 8
  let n369 := state.regs.getLsbD 9
  let n371 := state.regs.getLsbD 10
  let n373 := state.regs.getLsbD 11
  let n375 := state.regs.getLsbD 12
  let n81 := if n3 then false else n375
  let n82 := if n3 then false else n369
  let n83 := if n3 then false else n367
  let n84 := if n3 then false else n365
  let n85 := if n3 then false else n371
  let n86 := if n3 then false else n373
  let n88 := if n3 then false else n363
  let n95 := if n4 then n17 else n96
  let n97 := if n4 then n18 else n98
  let n99 := if n4 then n19 else n100
  let n101 := if n4 then n20 else n102
  let n103 := if n4 then n21 else n104
  let n105 := if n4 then n24 else n106
  let n107 := !n12
  let n108 := !n10
  let n109 := !n14
  let n110 := !n13
  let n112 := n98 && n96
  let n113 := n102 || n104
  let n114 := n5 || n6
  let n115 := n7 || n8
  let n119 := n15 || n16
  let n130 := if n81 then n81 else n106
  let n129 := if n81 then n82 else n100
  let n127 := if n81 then n84 else n96
  let n126 := if n81 then n86 else n104
  let n117 := n11 || n107
  let n116 := n9 || n108
  let n118 := n110 || n109
  let n128 := if n81 then n83 else n112
  let n125 := if n81 then n85 else n113
  let n120 := n114 || n115
  let n94 := if n88 then n130 else n81
  let n91 := if n88 then n129 else n82
  let n89 := if n88 then n127 else n84
  let n93 := if n88 then n126 else n86
  let n121 := n116 || n117
  let n122 := n118 || n119
  let n90 := if n88 then n128 else n83
  let n92 := if n88 then n125 else n85
  let n376 := if n3 then false else n94
  let n370 := if n3 then false else n91
  let n366 := if n3 then false else n89
  let n374 := if n3 then false else n93
  let n123 := n120 || n121
  let n368 := if n3 then false else n90
  let n372 := if n3 then false else n92
  let n124 := n123 || n122
  let n111 := !n124
  let n87 := n4 && n111
  let n364 := if n3 then false else n87
  let next : State := { regs := if clockEdge then BitVec.ofNat _ (RTL2Lean.pack [n95, n97, n99, n101, n103, n105, n364, n366, n368, n370, n372, n374, n376]) else BitVec.ofNat _ (RTL2Lean.pack [n96, n98, n100, n102, n104, n106, n88, n84, n83, n82, n85, n86, n81]) }
  (next, ⟨{ «io_pmp_0_cfg_a» := BitVec.ofNat _ (RTL2Lean.pack [n85, n86]), «io_pmp_0_cfg_l» := BitVec.ofNat _ (RTL2Lean.pack [n81]), «io_pmp_0_cfg_r» := BitVec.ofNat _ (RTL2Lean.pack [n84]), «io_pmp_0_cfg_w» := BitVec.ofNat _ (RTL2Lean.pack [n83]), «io_pmp_0_cfg_x» := BitVec.ofNat _ (RTL2Lean.pack [n82]) }, #[], #[]⟩)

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
