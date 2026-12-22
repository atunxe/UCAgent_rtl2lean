import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «_mem_arb_io_out_bits_addr» : BitVec 48
  «_mem_arb_io_out_bits_id» : BitVec 4
  «_mem_arb_io_out_valid» : BitVec 1
  «_wfiReq_delay_io_out» : BitVec 1
  «accept» : BitVec 1
  «auto_out_a_ready» : BitVec 1
  «flush» : BitVec 1
  «p0» : BitVec 40
  «p1» : BitVec 40
  «reset» : BitVec 1
  «v0» : BitVec 1
  «v1» : BitVec 1
  deriving Repr, Inhabited

structure Outputs where
  «auto_out_a_bits_address» : BitVec 48
  «auto_out_a_bits_source» : BitVec 4
  «auto_out_a_valid» : BitVec 1
  «r0» : BitVec 1
  «r1» : BitVec 1
  deriving Repr, Inhabited

structure State where
  regs : BitVec 54

structure Frame where
  outputs : Outputs
  events : Array RTL2Lean.Event
  enabledAssertions : Array Bool
  deriving Repr, Inhabited

def initialState (unconstrained : BitVec 54 := 0) : State :=
  { regs := (unconstrained &&& BitVec.ofNat _ 0x3fffffe7ffffff) }

def init (state : State) : Prop :=
  (state.regs &&& BitVec.ofNat _ 0x18000000) = BitVec.ofNat _ 0x0

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
def step (state : State) (input : Inputs) : State × Frame :=
  let n11 := input.«_mem_arb_io_out_bits_addr».getLsbD 0
  let n12 := input.«_mem_arb_io_out_bits_addr».getLsbD 1
  let n13 := input.«_mem_arb_io_out_bits_addr».getLsbD 2
  let n14 := input.«_mem_arb_io_out_bits_addr».getLsbD 3
  let n15 := input.«_mem_arb_io_out_bits_addr».getLsbD 4
  let n16 := input.«_mem_arb_io_out_bits_addr».getLsbD 5
  let n17 := input.«_mem_arb_io_out_bits_addr».getLsbD 6
  let n18 := input.«_mem_arb_io_out_bits_addr».getLsbD 7
  let n19 := input.«_mem_arb_io_out_bits_addr».getLsbD 8
  let n20 := input.«_mem_arb_io_out_bits_addr».getLsbD 9
  let n21 := input.«_mem_arb_io_out_bits_addr».getLsbD 10
  let n22 := input.«_mem_arb_io_out_bits_addr».getLsbD 11
  let n23 := input.«_mem_arb_io_out_bits_addr».getLsbD 12
  let n24 := input.«_mem_arb_io_out_bits_addr».getLsbD 13
  let n25 := input.«_mem_arb_io_out_bits_addr».getLsbD 14
  let n26 := input.«_mem_arb_io_out_bits_addr».getLsbD 15
  let n27 := input.«_mem_arb_io_out_bits_addr».getLsbD 16
  let n28 := input.«_mem_arb_io_out_bits_addr».getLsbD 17
  let n29 := input.«_mem_arb_io_out_bits_addr».getLsbD 18
  let n30 := input.«_mem_arb_io_out_bits_addr».getLsbD 19
  let n31 := input.«_mem_arb_io_out_bits_addr».getLsbD 20
  let n32 := input.«_mem_arb_io_out_bits_addr».getLsbD 21
  let n33 := input.«_mem_arb_io_out_bits_addr».getLsbD 22
  let n34 := input.«_mem_arb_io_out_bits_addr».getLsbD 23
  let n35 := input.«_mem_arb_io_out_bits_addr».getLsbD 24
  let n36 := input.«_mem_arb_io_out_bits_addr».getLsbD 25
  let n37 := input.«_mem_arb_io_out_bits_addr».getLsbD 26
  let n38 := input.«_mem_arb_io_out_bits_addr».getLsbD 27
  let n39 := input.«_mem_arb_io_out_bits_addr».getLsbD 28
  let n40 := input.«_mem_arb_io_out_bits_addr».getLsbD 29
  let n41 := input.«_mem_arb_io_out_bits_addr».getLsbD 30
  let n42 := input.«_mem_arb_io_out_bits_addr».getLsbD 31
  let n43 := input.«_mem_arb_io_out_bits_addr».getLsbD 32
  let n44 := input.«_mem_arb_io_out_bits_addr».getLsbD 33
  let n45 := input.«_mem_arb_io_out_bits_addr».getLsbD 34
  let n46 := input.«_mem_arb_io_out_bits_addr».getLsbD 35
  let n47 := input.«_mem_arb_io_out_bits_addr».getLsbD 36
  let n48 := input.«_mem_arb_io_out_bits_addr».getLsbD 37
  let n49 := input.«_mem_arb_io_out_bits_addr».getLsbD 38
  let n50 := input.«_mem_arb_io_out_bits_addr».getLsbD 39
  let n51 := input.«_mem_arb_io_out_bits_addr».getLsbD 40
  let n52 := input.«_mem_arb_io_out_bits_addr».getLsbD 41
  let n53 := input.«_mem_arb_io_out_bits_addr».getLsbD 42
  let n54 := input.«_mem_arb_io_out_bits_addr».getLsbD 43
  let n55 := input.«_mem_arb_io_out_bits_addr».getLsbD 44
  let n56 := input.«_mem_arb_io_out_bits_addr».getLsbD 45
  let n57 := input.«_mem_arb_io_out_bits_addr».getLsbD 46
  let n58 := input.«_mem_arb_io_out_bits_addr».getLsbD 47
  let n59 := input.«_mem_arb_io_out_bits_id».getLsbD 0
  let n60 := input.«_mem_arb_io_out_bits_id».getLsbD 1
  let n61 := input.«_mem_arb_io_out_bits_id».getLsbD 2
  let n62 := input.«_mem_arb_io_out_bits_id».getLsbD 3
  let n9 := input.«_mem_arb_io_out_valid».getLsbD 0
  let n8 := input.«_wfiReq_delay_io_out».getLsbD 0
  let n6 := input.«accept».getLsbD 0
  let n10 := input.«auto_out_a_ready».getLsbD 0
  let n7 := input.«flush».getLsbD 0
  let n63 := input.«p0».getLsbD 0
  let n64 := input.«p0».getLsbD 1
  let n65 := input.«p0».getLsbD 2
  let n66 := input.«p0».getLsbD 3
  let n67 := input.«p0».getLsbD 4
  let n68 := input.«p0».getLsbD 5
  let n69 := input.«p0».getLsbD 6
  let n70 := input.«p0».getLsbD 7
  let n71 := input.«p0».getLsbD 8
  let n72 := input.«p0».getLsbD 9
  let n73 := input.«p0».getLsbD 10
  let n74 := input.«p0».getLsbD 11
  let n75 := input.«p0».getLsbD 12
  let n76 := input.«p0».getLsbD 13
  let n77 := input.«p0».getLsbD 14
  let n78 := input.«p0».getLsbD 15
  let n79 := input.«p0».getLsbD 16
  let n80 := input.«p0».getLsbD 17
  let n81 := input.«p0».getLsbD 18
  let n82 := input.«p0».getLsbD 19
  let n83 := input.«p0».getLsbD 20
  let n84 := input.«p0».getLsbD 21
  let n85 := input.«p0».getLsbD 22
  let n86 := input.«p0».getLsbD 23
  let n87 := input.«p0».getLsbD 24
  let n88 := input.«p0».getLsbD 25
  let n89 := input.«p0».getLsbD 26
  let n90 := input.«p0».getLsbD 27
  let n91 := input.«p0».getLsbD 28
  let n92 := input.«p0».getLsbD 29
  let n93 := input.«p0».getLsbD 30
  let n94 := input.«p0».getLsbD 31
  let n95 := input.«p0».getLsbD 32
  let n96 := input.«p0».getLsbD 33
  let n97 := input.«p0».getLsbD 34
  let n98 := input.«p0».getLsbD 35
  let n99 := input.«p0».getLsbD 36
  let n100 := input.«p0».getLsbD 37
  let n101 := input.«p0».getLsbD 38
  let n102 := input.«p0».getLsbD 39
  let n103 := input.«p1».getLsbD 0
  let n104 := input.«p1».getLsbD 1
  let n105 := input.«p1».getLsbD 2
  let n106 := input.«p1».getLsbD 3
  let n107 := input.«p1».getLsbD 4
  let n108 := input.«p1».getLsbD 5
  let n109 := input.«p1».getLsbD 6
  let n110 := input.«p1».getLsbD 7
  let n111 := input.«p1».getLsbD 8
  let n112 := input.«p1».getLsbD 9
  let n113 := input.«p1».getLsbD 10
  let n114 := input.«p1».getLsbD 11
  let n115 := input.«p1».getLsbD 12
  let n116 := input.«p1».getLsbD 13
  let n117 := input.«p1».getLsbD 14
  let n118 := input.«p1».getLsbD 15
  let n119 := input.«p1».getLsbD 16
  let n120 := input.«p1».getLsbD 17
  let n121 := input.«p1».getLsbD 18
  let n122 := input.«p1».getLsbD 19
  let n123 := input.«p1».getLsbD 20
  let n124 := input.«p1».getLsbD 21
  let n125 := input.«p1».getLsbD 22
  let n126 := input.«p1».getLsbD 23
  let n127 := input.«p1».getLsbD 24
  let n128 := input.«p1».getLsbD 25
  let n129 := input.«p1».getLsbD 26
  let n130 := input.«p1».getLsbD 27
  let n131 := input.«p1».getLsbD 28
  let n132 := input.«p1».getLsbD 29
  let n133 := input.«p1».getLsbD 30
  let n134 := input.«p1».getLsbD 31
  let n135 := input.«p1».getLsbD 32
  let n136 := input.«p1».getLsbD 33
  let n137 := input.«p1».getLsbD 34
  let n138 := input.«p1».getLsbD 35
  let n139 := input.«p1».getLsbD 36
  let n140 := input.«p1».getLsbD 37
  let n141 := input.«p1».getLsbD 38
  let n142 := input.«p1».getLsbD 39
  let n3 := input.«reset».getLsbD 0
  let n4 := input.«v0».getLsbD 0
  let n5 := input.«v1».getLsbD 0
  let n145 := state.regs.getLsbD 0
  let n146 := state.regs.getLsbD 1
  let n147 := state.regs.getLsbD 2
  let n148 := state.regs.getLsbD 3
  let n149 := state.regs.getLsbD 4
  let n150 := state.regs.getLsbD 5
  let n151 := state.regs.getLsbD 6
  let n152 := state.regs.getLsbD 7
  let n153 := state.regs.getLsbD 8
  let n154 := state.regs.getLsbD 9
  let n155 := state.regs.getLsbD 10
  let n156 := state.regs.getLsbD 11
  let n157 := state.regs.getLsbD 12
  let n158 := state.regs.getLsbD 13
  let n159 := state.regs.getLsbD 14
  let n160 := state.regs.getLsbD 15
  let n161 := state.regs.getLsbD 16
  let n162 := state.regs.getLsbD 17
  let n163 := state.regs.getLsbD 18
  let n164 := state.regs.getLsbD 19
  let n165 := state.regs.getLsbD 20
  let n166 := state.regs.getLsbD 21
  let n167 := state.regs.getLsbD 22
  let n168 := state.regs.getLsbD 23
  let n169 := state.regs.getLsbD 24
  let n170 := state.regs.getLsbD 25
  let n171 := state.regs.getLsbD 26
  let n173 := state.regs.getLsbD 27
  let n175 := state.regs.getLsbD 28
  let n176 := state.regs.getLsbD 29
  let n177 := state.regs.getLsbD 30
  let n178 := state.regs.getLsbD 31
  let n179 := state.regs.getLsbD 32
  let n180 := state.regs.getLsbD 33
  let n181 := state.regs.getLsbD 34
  let n182 := state.regs.getLsbD 35
  let n183 := state.regs.getLsbD 36
  let n184 := state.regs.getLsbD 37
  let n185 := state.regs.getLsbD 38
  let n186 := state.regs.getLsbD 39
  let n187 := state.regs.getLsbD 40
  let n188 := state.regs.getLsbD 41
  let n189 := state.regs.getLsbD 42
  let n190 := state.regs.getLsbD 43
  let n191 := state.regs.getLsbD 44
  let n192 := state.regs.getLsbD 45
  let n193 := state.regs.getLsbD 46
  let n194 := state.regs.getLsbD 47
  let n195 := state.regs.getLsbD 48
  let n196 := state.regs.getLsbD 49
  let n197 := state.regs.getLsbD 50
  let n198 := state.regs.getLsbD 51
  let n199 := state.regs.getLsbD 52
  let n200 := state.regs.getLsbD 53
  let n201 := !n4
  let n202 := n17 != n182
  let n203 := n18 != n183
  let n204 := n19 != n184
  let n205 := n20 != n185
  let n206 := n21 != n186
  let n207 := n22 != n187
  let n208 := n23 != n188
  let n209 := n24 != n189
  let n210 := n25 != n190
  let n211 := n26 != n191
  let n212 := n27 != n192
  let n213 := n28 != n193
  let n214 := n29 != n194
  let n215 := n30 != n195
  let n216 := n31 != n196
  let n217 := n32 != n197
  let n218 := n33 != n198
  let n219 := n34 != n199
  let n220 := n35 != n200
  let n221 := n36 != n145
  let n222 := n37 != n146
  let n223 := n38 != n147
  let n224 := n39 != n148
  let n225 := n40 != n149
  let n226 := n41 != n150
  let n227 := n42 != n151
  let n228 := n43 != n152
  let n229 := n44 != n153
  let n230 := n45 != n154
  let n231 := n46 != n155
  let n232 := n47 != n156
  let n233 := n48 != n157
  let n234 := n49 != n158
  let n235 := n50 != n159
  let n236 := n51 != n160
  let n237 := n52 != n161
  let n238 := n53 != n162
  let n239 := n54 != n163
  let n240 := n55 != n164
  let n241 := n56 != n165
  let n242 := n57 != n166
  let n243 := n58 != n167
  let n244 := n59 != n168
  let n245 := n60 != n169
  let n246 := n61 != n170
  let n247 := n62 != n171
  let n248 := !n7
  let n250 := !n8
  let n274 := n176 || n177
  let n275 := n178 || n179
  let n277 := n180 || n181
  let n302 := !n175
  let n309 := !n10
  let n310 := !n3
  let n315 := n7 || n8
  let n143 := n201 && n6
  let n251 := n202 || n203
  let n252 := n204 || n205
  let n253 := n206 || n207
  let n254 := n208 || n209
  let n255 := n210 || n211
  let n256 := n212 || n213
  let n257 := n214 || n215
  let n258 := n216 || n217
  let n259 := n218 || n219
  let n260 := n220 || n221
  let n261 := n222 || n223
  let n262 := n224 || n225
  let n263 := n226 || n227
  let n264 := n228 || n229
  let n265 := n230 || n231
  let n266 := n232 || n233
  let n267 := n234 || n235
  let n268 := n236 || n237
  let n269 := n238 || n239
  let n270 := n240 || n241
  let n271 := n242 || n243
  let n272 := n244 || n245
  let n273 := n246 || n247
  let n249 := n9 && n248
  let n276 := n274 || n275
  let n312 := n3 || n302
  let n318 := n310 && n173
  let n322 := n310 && n4
  let n324 := n310 && n175
  let n305 := !n143
  let n306 := n4 && n143
  let n278 := n277 || n251
  let n279 := n252 || n253
  let n280 := n254 || n255
  let n281 := n256 || n257
  let n282 := n258 || n259
  let n283 := n260 || n261
  let n284 := n262 || n263
  let n285 := n264 || n265
  let n286 := n266 || n267
  let n287 := n268 || n269
  let n288 := n270 || n271
  let n289 := n272 || n273
  let n144 := n249 && n250
  let n321 := n322 && n5
  let n307 := !n306
  let n290 := n276 || n278
  let n291 := n279 || n280
  let n292 := n281 || n282
  let n293 := n283 || n284
  let n294 := n285 || n286
  let n300 := n287 || n288
  let n303 := n144 && n315
  let n308 := !n144
  let n316 := n318 && n144
  let n325 := n310 && n144
  let n319 := n321 && n6
  let n295 := n290 || n291
  let n296 := n292 || n293
  let n301 := n294 || n300
  let n304 := !n303
  let n323 := n324 && n308
  let n174 := n325 && n309
  let n320 := n319 && n305
  let n297 := n295 || n296
  let n298 := n301 || n289
  let n172 := n323 && n8
  let n299 := n297 || n298
  let n311 := !n299
  let n313 := n144 && n311
  let n317 := n316 && n311
  let n314 := n312 || n313
  let ev_p0_goal_priority := if true && !n307 then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_both := if true && n320 then RTL2Lean.Event.hit else .quiet
  let ev_p2_goal_align := if true && !true then RTL2Lean.Event.failed else .quiet
  let ev_p3_goal_gate := if true && !n304 then RTL2Lean.Event.failed else .quiet
  let ev_p4_goal_hold := if true && !n314 then RTL2Lean.Event.failed else .quiet
  let ev_p5_goal_resume := if true && n317 then RTL2Lean.Event.hit else .quiet
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack [n36, n37, n38, n39, n40, n41, n42, n43, n44, n45, n46, n47, n48, n49, n50, n51, n52, n53, n54, n55, n56, n57, n58, n59, n60, n61, n62, n172, n174, false, false, false, false, false, false, n17, n18, n19, n20, n21, n22, n23, n24, n25, n26, n27, n28, n29, n30, n31, n32, n33, n34, n35]) }
  (next, ⟨{ «auto_out_a_bits_address» := BitVec.ofNat _ (RTL2Lean.pack [false, false, false, false, false, false, n17, n18, n19, n20, n21, n22, n23, n24, n25, n26, n27, n28, n29, n30, n31, n32, n33, n34, n35, n36, n37, n38, n39, n40, n41, n42, n43, n44, n45, n46, n47, n48, n49, n50, n51, n52, n53, n54, n55, n56, n57, n58]), «auto_out_a_bits_source» := BitVec.ofNat _ (RTL2Lean.pack [n59, n60, n61, n62]), «auto_out_a_valid» := BitVec.ofNat _ (RTL2Lean.pack [n144]), «r0» := BitVec.ofNat _ (RTL2Lean.pack [n6]), «r1» := BitVec.ofNat _ (RTL2Lean.pack [n143]) }, #[ev_p0_goal_priority, ev_p1_goal_both, ev_p2_goal_align, ev_p3_goal_gate, ev_p4_goal_hold, ev_p5_goal_resume], #[true, false, true, true, true, false]⟩)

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

def p0_goal_priority_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_priority_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_priority_holds f
def p0_goal_priority_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_priority_holds (frameAt s inputs n)

def p1_goal_both_hit (frame : Frame) : Prop := frame.events[1]! = .hit
def p1_goal_both_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p1_goal_both_hit f

def p2_goal_align_holds (frame : Frame) : Prop := frame.events[2]! ≠ .failed
def p2_goal_align_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p2_goal_align_holds f
def p2_goal_align_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p2_goal_align_holds (frameAt s inputs n)

def p3_goal_gate_holds (frame : Frame) : Prop := frame.events[3]! ≠ .failed
def p3_goal_gate_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p3_goal_gate_holds f
def p3_goal_gate_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p3_goal_gate_holds (frameAt s inputs n)

def p4_goal_hold_holds (frame : Frame) : Prop := frame.events[4]! ≠ .failed
def p4_goal_hold_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p4_goal_hold_holds f
def p4_goal_hold_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p4_goal_hold_holds (frameAt s inputs n)

def p5_goal_resume_hit (frame : Frame) : Prop := frame.events[5]! = .hit
def p5_goal_resume_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p5_goal_resume_hit f

end Model
