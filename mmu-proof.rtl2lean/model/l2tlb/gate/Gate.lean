import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «_mem_arb_io_out_bits_addr» : BitVec 48
  «_mem_arb_io_out_bits_id» : BitVec 4
  «_mem_arb_io_out_valid» : BitVec 1
  «auto_out_a_ready» : BitVec 1
  «flush» : BitVec 1
  «io_wfi_wfiReq» : BitVec 1
  «reset» : BitVec 1
  «waiting» : BitVec 16
  deriving Repr, Inhabited

structure Outputs where
  «auto_out_a_bits_address» : BitVec 48
  «auto_out_a_bits_source» : BitVec 4
  «auto_out_a_valid» : BitVec 1
  «io_wfi_wfiSafe» : BitVec 1
  deriving Repr, Inhabited

structure State where
  regs : BitVec 58

structure Frame where
  outputs : Outputs
  events : Array RTL2Lean.Event
  enabledAssertions : Array Bool
  deriving Repr, Inhabited

def initialState (unconstrained : BitVec 58 := 0) : State :=
  { regs := (unconstrained &&& BitVec.ofNat _ 0x3ffffe1ffffffff) }

def init (state : State) : Prop :=
  (state.regs &&& BitVec.ofNat _ 0x1e00000000) = BitVec.ofNat _ 0x0

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
def step (state : State) (input : Inputs) : State × Frame :=
  let n8 := input.«_mem_arb_io_out_bits_addr».getLsbD 0
  let n9 := input.«_mem_arb_io_out_bits_addr».getLsbD 1
  let n10 := input.«_mem_arb_io_out_bits_addr».getLsbD 2
  let n11 := input.«_mem_arb_io_out_bits_addr».getLsbD 3
  let n12 := input.«_mem_arb_io_out_bits_addr».getLsbD 4
  let n13 := input.«_mem_arb_io_out_bits_addr».getLsbD 5
  let n14 := input.«_mem_arb_io_out_bits_addr».getLsbD 6
  let n15 := input.«_mem_arb_io_out_bits_addr».getLsbD 7
  let n16 := input.«_mem_arb_io_out_bits_addr».getLsbD 8
  let n17 := input.«_mem_arb_io_out_bits_addr».getLsbD 9
  let n18 := input.«_mem_arb_io_out_bits_addr».getLsbD 10
  let n19 := input.«_mem_arb_io_out_bits_addr».getLsbD 11
  let n20 := input.«_mem_arb_io_out_bits_addr».getLsbD 12
  let n21 := input.«_mem_arb_io_out_bits_addr».getLsbD 13
  let n22 := input.«_mem_arb_io_out_bits_addr».getLsbD 14
  let n23 := input.«_mem_arb_io_out_bits_addr».getLsbD 15
  let n24 := input.«_mem_arb_io_out_bits_addr».getLsbD 16
  let n25 := input.«_mem_arb_io_out_bits_addr».getLsbD 17
  let n26 := input.«_mem_arb_io_out_bits_addr».getLsbD 18
  let n27 := input.«_mem_arb_io_out_bits_addr».getLsbD 19
  let n28 := input.«_mem_arb_io_out_bits_addr».getLsbD 20
  let n29 := input.«_mem_arb_io_out_bits_addr».getLsbD 21
  let n30 := input.«_mem_arb_io_out_bits_addr».getLsbD 22
  let n31 := input.«_mem_arb_io_out_bits_addr».getLsbD 23
  let n32 := input.«_mem_arb_io_out_bits_addr».getLsbD 24
  let n33 := input.«_mem_arb_io_out_bits_addr».getLsbD 25
  let n34 := input.«_mem_arb_io_out_bits_addr».getLsbD 26
  let n35 := input.«_mem_arb_io_out_bits_addr».getLsbD 27
  let n36 := input.«_mem_arb_io_out_bits_addr».getLsbD 28
  let n37 := input.«_mem_arb_io_out_bits_addr».getLsbD 29
  let n38 := input.«_mem_arb_io_out_bits_addr».getLsbD 30
  let n39 := input.«_mem_arb_io_out_bits_addr».getLsbD 31
  let n40 := input.«_mem_arb_io_out_bits_addr».getLsbD 32
  let n41 := input.«_mem_arb_io_out_bits_addr».getLsbD 33
  let n42 := input.«_mem_arb_io_out_bits_addr».getLsbD 34
  let n43 := input.«_mem_arb_io_out_bits_addr».getLsbD 35
  let n44 := input.«_mem_arb_io_out_bits_addr».getLsbD 36
  let n45 := input.«_mem_arb_io_out_bits_addr».getLsbD 37
  let n46 := input.«_mem_arb_io_out_bits_addr».getLsbD 38
  let n47 := input.«_mem_arb_io_out_bits_addr».getLsbD 39
  let n48 := input.«_mem_arb_io_out_bits_addr».getLsbD 40
  let n49 := input.«_mem_arb_io_out_bits_addr».getLsbD 41
  let n50 := input.«_mem_arb_io_out_bits_addr».getLsbD 42
  let n51 := input.«_mem_arb_io_out_bits_addr».getLsbD 43
  let n52 := input.«_mem_arb_io_out_bits_addr».getLsbD 44
  let n53 := input.«_mem_arb_io_out_bits_addr».getLsbD 45
  let n54 := input.«_mem_arb_io_out_bits_addr».getLsbD 46
  let n55 := input.«_mem_arb_io_out_bits_addr».getLsbD 47
  let n56 := input.«_mem_arb_io_out_bits_id».getLsbD 0
  let n57 := input.«_mem_arb_io_out_bits_id».getLsbD 1
  let n58 := input.«_mem_arb_io_out_bits_id».getLsbD 2
  let n59 := input.«_mem_arb_io_out_bits_id».getLsbD 3
  let n7 := input.«_mem_arb_io_out_valid».getLsbD 0
  let n6 := input.«auto_out_a_ready».getLsbD 0
  let n5 := input.«flush».getLsbD 0
  let n4 := input.«io_wfi_wfiReq».getLsbD 0
  let n3 := input.«reset».getLsbD 0
  let n60 := input.«waiting».getLsbD 0
  let n61 := input.«waiting».getLsbD 1
  let n62 := input.«waiting».getLsbD 2
  let n63 := input.«waiting».getLsbD 3
  let n64 := input.«waiting».getLsbD 4
  let n65 := input.«waiting».getLsbD 5
  let n66 := input.«waiting».getLsbD 6
  let n67 := input.«waiting».getLsbD 7
  let n68 := input.«waiting».getLsbD 8
  let n69 := input.«waiting».getLsbD 9
  let n70 := input.«waiting».getLsbD 10
  let n71 := input.«waiting».getLsbD 11
  let n72 := input.«waiting».getLsbD 12
  let n73 := input.«waiting».getLsbD 13
  let n74 := input.«waiting».getLsbD 14
  let n75 := input.«waiting».getLsbD 15
  let n76 := state.regs.getLsbD 0
  let n78 := state.regs.getLsbD 1
  let n79 := state.regs.getLsbD 2
  let n80 := state.regs.getLsbD 3
  let n81 := state.regs.getLsbD 4
  let n82 := state.regs.getLsbD 5
  let n83 := state.regs.getLsbD 6
  let n84 := state.regs.getLsbD 7
  let n85 := state.regs.getLsbD 8
  let n86 := state.regs.getLsbD 9
  let n87 := state.regs.getLsbD 10
  let n88 := state.regs.getLsbD 11
  let n89 := state.regs.getLsbD 12
  let n90 := state.regs.getLsbD 13
  let n91 := state.regs.getLsbD 14
  let n92 := state.regs.getLsbD 15
  let n93 := state.regs.getLsbD 16
  let n94 := state.regs.getLsbD 17
  let n95 := state.regs.getLsbD 18
  let n96 := state.regs.getLsbD 19
  let n97 := state.regs.getLsbD 20
  let n98 := state.regs.getLsbD 21
  let n99 := state.regs.getLsbD 22
  let n100 := state.regs.getLsbD 23
  let n101 := state.regs.getLsbD 24
  let n102 := state.regs.getLsbD 25
  let n103 := state.regs.getLsbD 26
  let n104 := state.regs.getLsbD 27
  let n105 := state.regs.getLsbD 28
  let n106 := state.regs.getLsbD 29
  let n107 := state.regs.getLsbD 30
  let n108 := state.regs.getLsbD 31
  let n109 := state.regs.getLsbD 32
  let n111 := state.regs.getLsbD 33
  let n113 := state.regs.getLsbD 34
  let n115 := state.regs.getLsbD 35
  let n117 := state.regs.getLsbD 36
  let n118 := state.regs.getLsbD 37
  let n120 := state.regs.getLsbD 38
  let n121 := state.regs.getLsbD 39
  let n122 := state.regs.getLsbD 40
  let n123 := state.regs.getLsbD 41
  let n124 := state.regs.getLsbD 42
  let n125 := state.regs.getLsbD 43
  let n126 := state.regs.getLsbD 44
  let n127 := state.regs.getLsbD 45
  let n128 := state.regs.getLsbD 46
  let n129 := state.regs.getLsbD 47
  let n130 := state.regs.getLsbD 48
  let n131 := state.regs.getLsbD 49
  let n132 := state.regs.getLsbD 50
  let n133 := state.regs.getLsbD 51
  let n134 := state.regs.getLsbD 52
  let n135 := state.regs.getLsbD 53
  let n136 := state.regs.getLsbD 54
  let n137 := state.regs.getLsbD 55
  let n138 := state.regs.getLsbD 56
  let n139 := state.regs.getLsbD 57
  let n147 := n60 || n61
  let n155 := n126 != n14
  let n156 := n127 != n15
  let n157 := n128 != n16
  let n158 := n129 != n17
  let n159 := n130 != n18
  let n160 := n131 != n19
  let n161 := n132 != n20
  let n162 := n133 != n21
  let n163 := n134 != n22
  let n164 := n135 != n23
  let n165 := n136 != n24
  let n166 := n137 != n25
  let n167 := n138 != n26
  let n168 := n139 != n27
  let n169 := n78 != n28
  let n170 := n79 != n29
  let n171 := n80 != n30
  let n172 := n81 != n31
  let n173 := n82 != n32
  let n174 := n83 != n33
  let n175 := n84 != n34
  let n176 := n85 != n35
  let n177 := n86 != n36
  let n178 := n87 != n37
  let n179 := n88 != n38
  let n180 := n89 != n39
  let n181 := n90 != n40
  let n182 := n91 != n41
  let n183 := n92 != n42
  let n184 := n93 != n43
  let n185 := n94 != n44
  let n186 := n95 != n45
  let n187 := n96 != n46
  let n188 := n97 != n47
  let n189 := n98 != n48
  let n190 := n99 != n49
  let n191 := n100 != n50
  let n192 := n101 != n51
  let n193 := n102 != n52
  let n194 := n103 != n53
  let n195 := n104 != n54
  let n196 := n105 != n55
  let n197 := n106 != n56
  let n198 := n107 != n57
  let n199 := n108 != n58
  let n200 := n109 != n59
  let n202 := !n118
  let n203 := !n5
  let n205 := n120 || n121
  let n206 := n122 || n123
  let n207 := n124 || n125
  let n256 := n62 || n63
  let n257 := n64 || n65
  let n258 := n66 || n67
  let n259 := n68 || n69
  let n260 := n70 || n71
  let n261 := n72 || n73
  let n262 := n74 || n75
  let n270 := !n113
  let n271 := !n115
  let n272 := !n117
  let n274 := !n6
  let n275 := !n3
  let n282 := n113 && n76
  let n146 := n147 || n62
  let n208 := n155 || n156
  let n209 := n157 || n158
  let n210 := n159 || n160
  let n211 := n161 || n162
  let n212 := n163 || n164
  let n213 := n165 || n166
  let n214 := n167 || n168
  let n215 := n169 || n170
  let n216 := n171 || n172
  let n217 := n173 || n174
  let n218 := n175 || n176
  let n219 := n177 || n178
  let n220 := n179 || n180
  let n221 := n181 || n182
  let n222 := n183 || n184
  let n223 := n185 || n186
  let n224 := n187 || n188
  let n225 := n189 || n190
  let n226 := n191 || n192
  let n227 := n193 || n194
  let n228 := n195 || n196
  let n229 := n197 || n198
  let n230 := n199 || n200
  let n201 := n7 && n203
  let n231 := n205 || n206
  let n263 := n147 || n256
  let n264 := n257 || n258
  let n265 := n259 || n260
  let n266 := n261 || n262
  let n278 := n270 || n76
  let n114 := n275 && n4
  let n288 := n275 && n117
  let n289 := n275 && n115
  let n145 := n146 || n63
  let n232 := n207 || n208
  let n233 := n209 || n210
  let n234 := n211 || n212
  let n235 := n213 || n214
  let n236 := n215 || n216
  let n237 := n217 || n218
  let n238 := n219 || n220
  let n239 := n221 || n222
  let n240 := n223 || n224
  let n241 := n225 || n226
  let n242 := n227 || n228
  let n243 := n229 || n230
  let n77 := n201 && n202
  let n267 := n263 || n264
  let n268 := n265 || n266
  let n287 := n288 && n115
  let n144 := n145 || n64
  let n244 := n231 || n232
  let n245 := n233 || n234
  let n246 := n235 || n236
  let n247 := n237 || n238
  let n248 := n239 || n240
  let n249 := n241 || n242
  let n273 := !n77
  let n284 := n111 && n77
  let n290 := n275 && n77
  let n269 := n267 || n268
  let n286 := n287 && n203
  let n143 := n144 || n65
  let n250 := n244 || n245
  let n251 := n246 || n247
  let n252 := n248 || n249
  let n279 := n271 || n273
  let n285 := n284 && n6
  let n116 := n290 && n274
  let n277 := !n269
  let n110 := n286 && n273
  let n142 := n143 || n66
  let n253 := n250 || n251
  let n254 := n252 || n243
  let n283 := n279 && n278
  let n112 := n289 && n277
  let n140 := n142 || n67
  let n255 := n253 || n254
  let n141 := n140 || n68
  let n276 := !n255
  let n154 := n141 || n69
  let n280 := n77 && n276
  let n153 := n154 || n70
  let n281 := n272 || n280
  let n152 := n153 || n71
  let n151 := n152 || n72
  let n150 := n151 || n73
  let n148 := n150 || n74
  let n149 := n148 || n75
  let n204 := !n149
  let n119 := n118 && n204
  let ev_p0_goal_format := if n275 && !true then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_hold := if n275 && !n281 then RTL2Lean.Event.failed else .quiet
  let ev_p2_goal_resume := if n275 && n285 then RTL2Lean.Event.hit else .quiet
  let ev_p3_goal_safe := if n275 && !n283 then RTL2Lean.Event.failed else .quiet
  let ev_p4_goal_idle := if n275 && n282 then RTL2Lean.Event.hit else .quiet
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack [n119, n28, n29, n30, n31, n32, n33, n34, n35, n36, n37, n38, n39, n40, n41, n42, n43, n44, n45, n46, n47, n48, n49, n50, n51, n52, n53, n54, n55, n56, n57, n58, n59, n110, n112, n114, n116, n4, false, false, false, false, false, false, n14, n15, n16, n17, n18, n19, n20, n21, n22, n23, n24, n25, n26, n27]) }
  (next, ⟨{ «auto_out_a_bits_address» := BitVec.ofNat _ (RTL2Lean.pack [false, false, false, false, false, false, n14, n15, n16, n17, n18, n19, n20, n21, n22, n23, n24, n25, n26, n27, n28, n29, n30, n31, n32, n33, n34, n35, n36, n37, n38, n39, n40, n41, n42, n43, n44, n45, n46, n47, n48, n49, n50, n51, n52, n53, n54, n55]), «auto_out_a_bits_source» := BitVec.ofNat _ (RTL2Lean.pack [n56, n57, n58, n59]), «auto_out_a_valid» := BitVec.ofNat _ (RTL2Lean.pack [n77]), «io_wfi_wfiSafe» := BitVec.ofNat _ (RTL2Lean.pack [n76]) }, #[ev_p0_goal_format, ev_p1_goal_hold, ev_p2_goal_resume, ev_p3_goal_safe, ev_p4_goal_idle], #[n275, n275, false, n275, false]⟩)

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

def p0_goal_format_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_format_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_format_holds f
def p0_goal_format_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_format_holds (frameAt s inputs n)

def p1_goal_hold_holds (frame : Frame) : Prop := frame.events[1]! ≠ .failed
def p1_goal_hold_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p1_goal_hold_holds f
def p1_goal_hold_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p1_goal_hold_holds (frameAt s inputs n)

def p2_goal_resume_hit (frame : Frame) : Prop := frame.events[2]! = .hit
def p2_goal_resume_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p2_goal_resume_hit f

def p3_goal_safe_holds (frame : Frame) : Prop := frame.events[3]! ≠ .failed
def p3_goal_safe_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p3_goal_safe_holds f
def p3_goal_safe_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p3_goal_safe_holds (frameAt s inputs n)

def p4_goal_idle_hit (frame : Frame) : Prop := frame.events[4]! = .hit
def p4_goal_idle_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p4_goal_idle_hit f

end Model
