import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «state_0» : BitVec 3
  «state_1» : BitVec 3
  «state_2» : BitVec 3
  «state_3» : BitVec 3
  «state_4» : BitVec 3
  «state_5» : BitVec 3
  «state_6» : BitVec 3
  «state_7» : BitVec 3
  «wakeup_stall» : BitVec 1
  deriving Repr, Inhabited

structure Outputs where
  «io_req_ready» : BitVec 1
  «io_resp_valid» : BitVec 1
  «selected» : BitVec 3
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
  let n4 := input.«state_0».getLsbD 0
  let n5 := input.«state_0».getLsbD 1
  let n6 := input.«state_0».getLsbD 2
  let n7 := input.«state_1».getLsbD 0
  let n8 := input.«state_1».getLsbD 1
  let n9 := input.«state_1».getLsbD 2
  let n10 := input.«state_2».getLsbD 0
  let n11 := input.«state_2».getLsbD 1
  let n12 := input.«state_2».getLsbD 2
  let n13 := input.«state_3».getLsbD 0
  let n14 := input.«state_3».getLsbD 1
  let n15 := input.«state_3».getLsbD 2
  let n16 := input.«state_4».getLsbD 0
  let n17 := input.«state_4».getLsbD 1
  let n18 := input.«state_4».getLsbD 2
  let n19 := input.«state_5».getLsbD 0
  let n20 := input.«state_5».getLsbD 1
  let n21 := input.«state_5».getLsbD 2
  let n22 := input.«state_6».getLsbD 0
  let n23 := input.«state_6».getLsbD 1
  let n24 := input.«state_6».getLsbD 2
  let n25 := input.«state_7».getLsbD 0
  let n26 := input.«state_7».getLsbD 1
  let n27 := input.«state_7».getLsbD 2
  let n3 := input.«wakeup_stall».getLsbD 0
  let n33 := !n26
  let n34 := !n27
  let n35 := !n23
  let n36 := !n24
  let n37 := !n20
  let n38 := !n21
  let n39 := !n17
  let n40 := !n18
  let n41 := !n5
  let n42 := !n6
  let n43 := !n8
  let n44 := !n9
  let n45 := !n14
  let n46 := !n15
  let n47 := !n11
  let n48 := !n12
  let n56 := !n3
  let n95 := n4 || n5
  let n97 := n22 || n23
  let n99 := n16 || n17
  let n101 := n10 || n11
  let n103 := n25 || n26
  let n105 := n19 || n20
  let n107 := n13 || n14
  let n109 := n7 || n8
  let n85 := n25 || n33
  let n93 := n22 || n35
  let n87 := n19 || n37
  let n81 := n16 || n39
  let n79 := n4 || n41
  let n91 := n7 || n43
  let n89 := n13 || n45
  let n83 := n10 || n47
  let n96 := n95 || n6
  let n98 := n97 || n24
  let n100 := n99 || n18
  let n102 := n101 || n12
  let n104 := n103 || n27
  let n106 := n105 || n21
  let n108 := n107 || n15
  let n110 := n109 || n9
  let n86 := n85 || n34
  let n94 := n93 || n36
  let n88 := n87 || n38
  let n82 := n81 || n40
  let n80 := n79 || n42
  let n92 := n91 || n44
  let n90 := n89 || n46
  let n84 := n83 || n48
  let n52 := !n96
  let n74 := !n98
  let n77 := !n100
  let n49 := !n102
  let n72 := !n104
  let n78 := !n106
  let n50 := !n108
  let n53 := !n110
  let n58 := !n86
  let n60 := !n94
  let n66 := !n88
  let n65 := !n82
  let n69 := !n80
  let n70 := !n92
  let n68 := !n90
  let n67 := !n84
  let n76 := n77 || n78
  let n51 := n49 || n50
  let n54 := n52 || n53
  let n62 := n65 || n66
  let n63 := n69 || n70
  let n64 := n67 || n68
  let n75 := n54 || n51
  let n111 := if n62 then n82 else n94
  let n112 := !n62
  let n113 := if n63 then n80 else n84
  let n114 := !n63
  let n61 := n63 || n64
  let n73 := n75 || n76
  let n30 := if n61 then n113 else n111
  let n31 := if n61 then n114 else n112
  let n32 := !n61
  let n59 := n61 || n62
  let n71 := n73 || n74
  let n57 := n59 || n60
  let n28 := n71 || n72
  let n55 := n57 || n58
  let n29 := n55 && n56
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{ «io_req_ready» := BitVec.ofNat _ (RTL2Lean.pack [n28]), «io_resp_valid» := BitVec.ofNat _ (RTL2Lean.pack [n29]), «selected» := BitVec.ofNat _ (RTL2Lean.pack [n30, n31, n32]) }, #[], #[]⟩)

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
