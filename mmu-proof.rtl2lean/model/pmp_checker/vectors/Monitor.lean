import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «cmd» : BitVec 3
  «s» : BitVec 4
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
  let n6 := input.«cmd».getLsbD 0
  let n7 := input.«cmd».getLsbD 1
  let n8 := input.«cmd».getLsbD 2
  let n2 := input.«s».getLsbD 0
  let n3 := input.«s».getLsbD 1
  let n4 := input.«s».getLsbD 2
  let n5 := input.«s».getLsbD 3
  let n9 := !n4
  let n10 := !n3
  let n11 := !n2
  let n12 := !n5
  let n21 := !false
  let n33 := !n7
  let n34 := !n6
  let n35 := !n8
  let n227 := n6 || n7
  let n233 := n2 || n3
  let n235 := n4 || n5
  let n246 := n6 && n7
  let n231 := n9 || n5
  let n217 := n2 || n10
  let n214 := n11 || n10
  let n223 := n11 || n3
  let n215 := n4 || n12
  let n120 := n21 && n21
  let n211 := n6 || n33
  let n207 := n34 || n7
  let n209 := n34 || n33
  let n182 := !n227
  let n228 := n227 || n35
  let n247 := n227 || n8
  let n248 := n233 || n235
  let n178 := n246 && n8
  let n234 := n233 || n231
  let n237 := n217 || n235
  let n239 := n217 || n231
  let n236 := n214 || n235
  let n241 := n214 || n231
  let n232 := n223 || n231
  let n238 := n223 || n235
  let n216 := n214 || n215
  let n218 := n217 || n215
  let n224 := n223 || n215
  let n240 := n233 || n215
  let n137 := n120 && n120
  let n177 := !n211
  let n212 := n211 || n35
  let n213 := n211 || n8
  let n75 := !n207
  let n85 := n207 || n35
  let n208 := n207 || n8
  let n210 := n209 || n35
  let n79 := !n228
  let n258 := !n247
  let n264 := !n248
  let n271 := n248 || n247
  let n81 := n182 || n178
  let n260 := !n234
  let n262 := !n237
  let n183 := !n239
  let n261 := !n236
  let n266 := !n241
  let n259 := !n232
  let n269 := n238 || n247
  let n263 := !n216
  let n277 := !n218
  let n46 := !n224
  let n265 := !n240
  let n99 := n137 && n137
  let n71 := n177 || n178
  let n253 := !n212
  let n254 := !n213
  let n180 := !n85
  let n252 := !n208
  let n255 := !n210
  let n267 := n258 || n79
  let n83 := n81 && n85
  let n286 := n260 && n258
  let n290 := n262 && n258
  let n274 := n262 || n261
  let n288 := n261 && n258
  let n176 := n261 || n259
  let n273 := n260 || n259
  let n284 := n259 && n258
  let n302 := if n240 then n277 else false
  let n303 := if n240 then n277 else true
  let n65 := n46 || n264
  let n45 := n266 || n265
  let n96 := n99 && n99
  let n268 := n254 || n253
  let n77 := n75 || n180
  let n90 := n252 || n180
  let n282 := n183 && n255
  let n92 := n267 || n255
  let n295 := if n274 then true else n273
  let n299 := if n241 then n302 else false
  let n300 := if n241 then n302 else true
  let n301 := if n241 then n303 else false
  let n26 := if n239 then n45 else true
  let n37 := n45 && n46
  let n40 := n45 && n65
  let n169 := !n45
  let n275 := n45 || n263
  let n87 := n268 || n255
  let n19 := if n238 then n295 else false
  let n296 := if n273 then false else n299
  let n297 := if n273 then true else n300
  let n298 := if n273 then false else n301
  let n27 := !n26
  let n22 := if n275 then false else n248
  let n24 := !n275
  let n20 := !n19
  let n49 := n19 && n46
  let n68 := n19 && n65
  let n138 := n120 && n19
  let n164 := n21 && n19
  let n168 := n19 && n19
  let n292 := if n274 then false else n296
  let n293 := if n274 then false else n297
  let n294 := if n274 then false else n298
  let n184 := n27 || n183
  let n23 := !n22
  let n25 := !n24
  let n119 := n20 && n21
  let n125 := n20 && n20
  let n126 := n20 && n19
  let n187 := n49 || n49
  let n197 := n68 || n68
  let n103 := n137 && n138
  let n160 := n120 && n164
  let n167 := n120 && n168
  let n13 := if n238 then n292 else false
  let n15 := if n238 then n293 else true
  let n17 := if n238 then n294 else false
  let n56 := !n184
  let n195 := n23 || n24
  let n185 := n25 || n24
  let n111 := n119 && n120
  let n110 := n120 && n125
  let n127 := n19 || n126
  let n191 := n49 || n187
  let n201 := n68 || n197
  let n156 := n137 && n160
  let n155 := n167 && n160
  let n14 := !n13
  let n47 := n13 && n46
  let n66 := n13 && n65
  let n118 := n21 && n13
  let n16 := !n15
  let n36 := n15 && n46
  let n39 := n15 && n65
  let n134 := n15 != n169
  let n170 := n15 && n169
  let n18 := !n17
  let n48 := n17 && n46
  let n67 := n17 && n65
  let n122 := n17 && n15
  let n162 := n120 && n17
  let n63 := !n195
  let n42 := !n185
  let n101 := n137 && n111
  let n100 := n110 && n111
  let n113 := n110 && n19
  let n112 := n120 && n127
  let n193 := n49 || n191
  let n203 := n68 || n201
  let n153 := n155 && n156
  let n166 := n155 && n103
  let n123 := n21 && n14
  let n188 := n47 || n47
  let n198 := n66 || n66
  let n121 := n17 && n16
  let n38 := n36 != n37
  let n41 := n39 != n40
  let n135 := n18 && n134
  let n165 := n18 && n15
  let n172 := n18 && n170
  let n115 := n120 && n122
  let n102 := n100 && n101
  let n104 := n100 && n103
  let n114 := n112 || n113
  let n60 := n96 && n166
  let n124 := n123 && n120
  let n132 := n123 && n118
  let n140 := n123 && n123
  let n142 := n13 || n123
  let n189 := n188 || n188
  let n199 := n198 || n198
  let n117 := n120 && n121
  let n186 := n38 || n48
  let n196 := n41 || n67
  let n149 := n120 && n135
  let n161 := n120 && n165
  let n150 := n17 || n172
  let n130 := n114 || n104
  let n133 := n118 || n132
  let n242 := n140 && n140
  let n143 := n123 && n142
  let n108 := n117 && n124
  let n116 := n117 && n118
  let n190 := n47 || n186
  let n200 := n66 || n196
  let n148 := n149 && n118
  let n171 := n124 && n149
  let n159 := n161 && n124
  let n163 := n161 && n118
  let n147 := n120 && n150
  let n141 := n118 || n143
  let n105 := n115 || n116
  let n192 := n189 || n190
  let n202 := n199 || n200
  let n243 := n242 && n171
  let n157 := n162 || n163
  let n144 := n147 || n148
  let n139 := n140 && n141
  let n194 := n192 || n193
  let n204 := n202 || n203
  let n244 := n243 && n102
  let n109 := n133 || n139
  let n249 := !n194
  let n250 := !n204
  let n94 := n244 && n96
  let n106 := n108 && n109
  let n145 := n171 && n109
  let n158 := n159 && n109
  let n107 := n105 || n106
  let n146 := n144 || n145
  let n154 := n157 || n158
  let n136 := n102 && n107
  let n131 := n102 && n146
  let n151 := n153 && n154
  let n97 := n130 || n136
  let n128 := n130 || n131
  let n152 := n96 && n151
  let n98 := n96 && n97
  let n129 := n96 && n128
  let n61 := !n152
  let n54 := !n98
  let n43 := !n129
  let n62 := n60 && n61
  let n44 := n42 && n43
  let n64 := n63 && n43
  let n95 := n43 || n94
  let n175 := !n62
  let n50 := if n275 then n44 else n249
  let n69 := if n275 then n64 else n250
  let n245 := !n95
  let n51 := n175 || n176
  let n57 := n245 || n94
  let n52 := n50 && n51
  let n70 := n69 && n51
  let n53 := n56 && n57
  let n309 := if n52 then true else n239
  let n304 := if n70 then true else n239
  let n55 := n53 && n54
  let n58 := if n239 then n55 else true
  let n59 := n58 && n51
  let n173 := n52 || n59
  let n174 := n70 || n59
  let n310 := if n173 then n309 else false
  let n305 := if n174 then n304 else false
  let n311 := if n173 then n310 else false
  let n306 := if n174 then n305 else false
  let n312 := if n173 then n311 else false
  let n307 := if n174 then n306 else false
  let n32 := if n173 then n312 else false
  let n308 := if n174 then n307 else false
  let n28 := !n32
  let n73 := !n308
  let n29 := !n28
  let n72 := n71 && n28
  let n76 := n75 && n28
  let n80 := n79 && n28
  let n82 := n81 && n28
  let n219 := n28 || n28
  let n74 := n71 && n73
  let n78 := n77 && n73
  let n84 := n83 && n73
  let n226 := n32 || n29
  let n179 := if n85 then n76 else n219
  let n86 := n74 || n72
  let n181 := n84 || n82
  let n89 := n78 || n179
  let n88 := n86 != n87
  let n30 := n181 || n80
  let n91 := n89 != n90
  let n220 := n86 || n89
  let n31 := !n30
  let n93 := n30 != n92
  let n270 := n269 || n30
  let n272 := n271 || n30
  let n225 := n88 || n91
  let n221 := n219 || n220
  let n229 := n226 || n220
  let n205 := n226 || n225
  let n222 := n221 || n30
  let n230 := n229 || n31
  let n206 := n205 || n93
  let n256 := !n222
  let n257 := !n230
  let n251 := !n206
  let n278 := n277 && n256
  let n279 := n46 && n256
  let n281 := n266 && n256
  let n283 := n282 && n256
  let n285 := n284 && n256
  let n287 := n286 && n256
  let n289 := n288 && n256
  let n291 := n290 && n257
  let n276 := n263 && n251
  let n280 := n265 && n251
  let ev_p0_goal_strict0 := if true && !n272 then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_strict1 := if true && !n270 then RTL2Lean.Event.failed else .quiet
  let ev_p2_goal_window2 := if true && n291 then RTL2Lean.Event.hit else .quiet
  let ev_p3_goal_window3 := if true && n289 then RTL2Lean.Event.hit else .quiet
  let ev_p4_goal_window4 := if true && n287 then RTL2Lean.Event.hit else .quiet
  let ev_p5_goal_window5 := if true && n285 then RTL2Lean.Event.hit else .quiet
  let ev_p6_goal_priority := if true && n283 then RTL2Lean.Event.hit else .quiet
  let ev_p7_goal_edge7 := if true && n281 then RTL2Lean.Event.hit else .quiet
  let ev_p8_goal_edge8 := if true && n280 then RTL2Lean.Event.hit else .quiet
  let ev_p9_goal_edge9 := if true && n279 then RTL2Lean.Event.hit else .quiet
  let ev_p10_goal_edge10 := if true && n278 then RTL2Lean.Event.hit else .quiet
  let ev_p11_goal_edge11 := if true && n276 then RTL2Lean.Event.hit else .quiet
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{  }, #[ev_p0_goal_strict0, ev_p1_goal_strict1, ev_p2_goal_window2, ev_p3_goal_window3, ev_p4_goal_window4, ev_p5_goal_window5, ev_p6_goal_priority, ev_p7_goal_edge7, ev_p8_goal_edge8, ev_p9_goal_edge9, ev_p10_goal_edge10, ev_p11_goal_edge11], #[true, true, false, false, false, false, false, false, false, false, false, false]⟩)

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

def p0_goal_strict0_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_strict0_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_strict0_holds f
def p0_goal_strict0_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_strict0_holds (frameAt s inputs n)

def p1_goal_strict1_holds (frame : Frame) : Prop := frame.events[1]! ≠ .failed
def p1_goal_strict1_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p1_goal_strict1_holds f
def p1_goal_strict1_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p1_goal_strict1_holds (frameAt s inputs n)

def p2_goal_window2_hit (frame : Frame) : Prop := frame.events[2]! = .hit
def p2_goal_window2_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p2_goal_window2_hit f

def p3_goal_window3_hit (frame : Frame) : Prop := frame.events[3]! = .hit
def p3_goal_window3_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p3_goal_window3_hit f

def p4_goal_window4_hit (frame : Frame) : Prop := frame.events[4]! = .hit
def p4_goal_window4_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p4_goal_window4_hit f

def p5_goal_window5_hit (frame : Frame) : Prop := frame.events[5]! = .hit
def p5_goal_window5_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p5_goal_window5_hit f

def p6_goal_priority_hit (frame : Frame) : Prop := frame.events[6]! = .hit
def p6_goal_priority_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p6_goal_priority_hit f

def p7_goal_edge7_hit (frame : Frame) : Prop := frame.events[7]! = .hit
def p7_goal_edge7_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p7_goal_edge7_hit f

def p8_goal_edge8_hit (frame : Frame) : Prop := frame.events[8]! = .hit
def p8_goal_edge8_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p8_goal_edge8_hit f

def p9_goal_edge9_hit (frame : Frame) : Prop := frame.events[9]! = .hit
def p9_goal_edge9_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p9_goal_edge9_hit f

def p10_goal_edge10_hit (frame : Frame) : Prop := frame.events[10]! = .hit
def p10_goal_edge10_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p10_goal_edge10_hit f

def p11_goal_edge11_hit (frame : Frame) : Prop := frame.events[11]! = .hit
def p11_goal_edge11_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p11_goal_edge11_hit f

end Model
