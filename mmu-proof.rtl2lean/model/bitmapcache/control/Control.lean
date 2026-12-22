import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «_GEN_3» : BitVec 3
  «_GEN_4» : BitVec 4
  «bd_req» : BitVec 1
  «hitVec_0» : BitVec 1
  «hitVec_1» : BitVec 1
  «hitVec_2» : BitVec 1
  «hitVec_3» : BitVec 1
  «io_broadcast_ram_hold» : BitVec 1
  «io_csr_hgatp_changed» : BitVec 1
  «io_csr_mbmc_BCLEAR» : BitVec 1
  «io_csr_priv_virt_changed» : BitVec 1
  «io_csr_satp_changed» : BitVec 1
  «io_csr_vsatp_changed» : BitVec 1
  «io_r_req_valid» : BitVec 1
  «io_refill_valid» : BitVec 1
  «io_req_valid» : BitVec 1
  «io_resp_ready» : BitVec 1
  «io_sfence_valid» : BitVec 1
  «io_w_req_valid» : BitVec 1
  «mbistBd_ack» : BitVec 1
  «mbistBd_re» : BitVec 1
  «mbistBd_we» : BitVec 1
  «merged_bit» : BitVec 1
  «reset» : BitVec 1
  «te_cgen» : BitVec 1
  «valid» : BitVec 1
  «valid_1» : BitVec 1
  deriving Repr, Inhabited

structure Outputs where
  «enable» : BitVec 1
  «first» : BitVec 1
  «found» : BitVec 1
  «occupied» : BitVec 1
  «read_en» : BitVec 1
  «ready» : BitVec 1
  «second» : BitVec 1
  «victim» : BitVec 2
  «way» : BitVec 2
  «write_en» : BitVec 1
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
  let n28 := input.«_GEN_3».getLsbD 0
  let n29 := input.«_GEN_3».getLsbD 1
  let n30 := input.«_GEN_3».getLsbD 2
  let n31 := input.«_GEN_4».getLsbD 0
  let n32 := input.«_GEN_4».getLsbD 1
  let n33 := input.«_GEN_4».getLsbD 2
  let n34 := input.«_GEN_4».getLsbD 3
  let n14 := input.«bd_req».getLsbD 0
  let n16 := input.«hitVec_0».getLsbD 0
  let n17 := input.«hitVec_1».getLsbD 0
  let n18 := input.«hitVec_2».getLsbD 0
  let n19 := input.«hitVec_3».getLsbD 0
  let n25 := input.«io_broadcast_ram_hold».getLsbD 0
  let n12 := input.«io_csr_hgatp_changed».getLsbD 0
  let n26 := input.«io_csr_mbmc_BCLEAR».getLsbD 0
  let n13 := input.«io_csr_priv_virt_changed».getLsbD 0
  let n10 := input.«io_csr_satp_changed».getLsbD 0
  let n11 := input.«io_csr_vsatp_changed».getLsbD 0
  let n23 := input.«io_r_req_valid».getLsbD 0
  let n6 := input.«io_refill_valid».getLsbD 0
  let n4 := input.«io_req_valid».getLsbD 0
  let n5 := input.«io_resp_ready».getLsbD 0
  let n9 := input.«io_sfence_valid».getLsbD 0
  let n24 := input.«io_w_req_valid».getLsbD 0
  let n20 := input.«mbistBd_ack».getLsbD 0
  let n21 := input.«mbistBd_re».getLsbD 0
  let n22 := input.«mbistBd_we».getLsbD 0
  let n27 := input.«merged_bit».getLsbD 0
  let n3 := input.«reset».getLsbD 0
  let n15 := input.«te_cgen».getLsbD 0
  let n7 := input.«valid».getLsbD 0
  let n8 := input.«valid_1».getLsbD 0
  let n54 := n16 || n17
  let n55 := !n8
  let n59 := if n20 then n22 else n24
  let n60 := !n25
  let n61 := !n24
  let n66 := !n6
  let n72 := n9 || n10
  let n75 := n31 && n32
  let n76 := n33 && n34
  let n78 := if n26 then false else n27
  let n79 := !n18
  let n80 := !n16
  let n82 := if n30 then n29 else n28
  let n46 := !n54
  let n53 := n54 || n18
  let n56 := n55 || n5
  let n41 := n59 && n60
  let n62 := n61 && n23
  let n71 := n72 || n11
  let n81 := if n75 then n33 else n31
  let n77 := n75 && n76
  let n42 := if n3 then false else n78
  let n45 := if n54 then n80 else n79
  let n39 := n53 || n19
  let n35 := n56 && n66
  let n47 := n7 && n56
  let n64 := !n56
  let n67 := n4 && n56
  let n40 := if n20 then n21 else n62
  let n69 := n71 || n12
  let n43 := if n77 then n82 else n81
  let n44 := if n77 then n30 else n75
  let n68 := n35 && n4
  let n48 := n64 && n8
  let n51 := n64 && n7
  let n50 := n67 && n66
  let n70 := n69 || n13
  let n49 := n47 || n48
  let n52 := n50 || n51
  let n57 := !n70
  let n58 := n57 && n6
  let n63 := n57 && n49
  let n65 := n57 && n52
  let n74 := n68 || n58
  let n37 := if n3 then false else n63
  let n36 := if n3 then false else n65
  let n73 := n74 || n14
  let n38 := n15 || n73
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{ «enable» := BitVec.ofNat _ (RTL2Lean.pack [n38]), «first» := BitVec.ofNat _ (RTL2Lean.pack [n36]), «found» := BitVec.ofNat _ (RTL2Lean.pack [n39]), «occupied» := BitVec.ofNat _ (RTL2Lean.pack [n42]), «read_en» := BitVec.ofNat _ (RTL2Lean.pack [n40]), «ready» := BitVec.ofNat _ (RTL2Lean.pack [n35]), «second» := BitVec.ofNat _ (RTL2Lean.pack [n37]), «victim» := BitVec.ofNat _ (RTL2Lean.pack [n43, n44]), «way» := BitVec.ofNat _ (RTL2Lean.pack [n45, n46]), «write_en» := BitVec.ofNat _ (RTL2Lean.pack [n41]) }, #[], #[]⟩)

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
