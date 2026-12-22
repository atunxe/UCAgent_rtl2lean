import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «_mem_arb_io_out_bits_req_info_s2xlate» : BitVec 2
  «_mem_arb_io_out_bits_req_info_vpn» : BitVec 38
  «_mem_arb_io_out_valid» : BitVec 1
  «dup_vec_wait_0» : BitVec 1
  «dup_vec_wait_1» : BitVec 1
  «dup_vec_wait_2» : BitVec 1
  «dup_vec_wait_3» : BitVec 1
  «dup_vec_wait_4» : BitVec 1
  «dup_vec_wait_5» : BitVec 1
  «io_in_bits_req_info_s2xlate» : BitVec 2
  «io_in_bits_req_info_vpn» : BitVec 38
  «io_mem_req_ready» : BitVec 1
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
  let n82 := input.«_mem_arb_io_out_bits_req_info_s2xlate».getLsbD 0
  let n83 := input.«_mem_arb_io_out_bits_req_info_s2xlate».getLsbD 1
  let n44 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 0
  let n45 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 1
  let n46 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 2
  let n47 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 3
  let n48 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 4
  let n49 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 5
  let n50 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 6
  let n51 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 7
  let n52 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 8
  let n53 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 9
  let n54 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 10
  let n55 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 11
  let n56 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 12
  let n57 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 13
  let n58 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 14
  let n59 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 15
  let n60 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 16
  let n61 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 17
  let n62 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 18
  let n63 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 19
  let n64 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 20
  let n65 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 21
  let n66 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 22
  let n67 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 23
  let n68 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 24
  let n69 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 25
  let n70 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 26
  let n71 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 27
  let n72 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 28
  let n73 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 29
  let n74 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 30
  let n75 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 31
  let n76 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 32
  let n77 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 33
  let n78 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 34
  let n79 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 35
  let n80 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 36
  let n81 := input.«_mem_arb_io_out_bits_req_info_vpn».getLsbD 37
  let n3 := input.«_mem_arb_io_out_valid».getLsbD 0
  let n84 := input.«dup_vec_wait_0».getLsbD 0
  let n85 := input.«dup_vec_wait_1».getLsbD 0
  let n86 := input.«dup_vec_wait_2».getLsbD 0
  let n87 := input.«dup_vec_wait_3».getLsbD 0
  let n88 := input.«dup_vec_wait_4».getLsbD 0
  let n89 := input.«dup_vec_wait_5».getLsbD 0
  let n42 := input.«io_in_bits_req_info_s2xlate».getLsbD 0
  let n43 := input.«io_in_bits_req_info_s2xlate».getLsbD 1
  let n4 := input.«io_in_bits_req_info_vpn».getLsbD 0
  let n5 := input.«io_in_bits_req_info_vpn».getLsbD 1
  let n6 := input.«io_in_bits_req_info_vpn».getLsbD 2
  let n7 := input.«io_in_bits_req_info_vpn».getLsbD 3
  let n8 := input.«io_in_bits_req_info_vpn».getLsbD 4
  let n9 := input.«io_in_bits_req_info_vpn».getLsbD 5
  let n10 := input.«io_in_bits_req_info_vpn».getLsbD 6
  let n11 := input.«io_in_bits_req_info_vpn».getLsbD 7
  let n12 := input.«io_in_bits_req_info_vpn».getLsbD 8
  let n13 := input.«io_in_bits_req_info_vpn».getLsbD 9
  let n14 := input.«io_in_bits_req_info_vpn».getLsbD 10
  let n15 := input.«io_in_bits_req_info_vpn».getLsbD 11
  let n16 := input.«io_in_bits_req_info_vpn».getLsbD 12
  let n17 := input.«io_in_bits_req_info_vpn».getLsbD 13
  let n18 := input.«io_in_bits_req_info_vpn».getLsbD 14
  let n19 := input.«io_in_bits_req_info_vpn».getLsbD 15
  let n20 := input.«io_in_bits_req_info_vpn».getLsbD 16
  let n21 := input.«io_in_bits_req_info_vpn».getLsbD 17
  let n22 := input.«io_in_bits_req_info_vpn».getLsbD 18
  let n23 := input.«io_in_bits_req_info_vpn».getLsbD 19
  let n24 := input.«io_in_bits_req_info_vpn».getLsbD 20
  let n25 := input.«io_in_bits_req_info_vpn».getLsbD 21
  let n26 := input.«io_in_bits_req_info_vpn».getLsbD 22
  let n27 := input.«io_in_bits_req_info_vpn».getLsbD 23
  let n28 := input.«io_in_bits_req_info_vpn».getLsbD 24
  let n29 := input.«io_in_bits_req_info_vpn».getLsbD 25
  let n30 := input.«io_in_bits_req_info_vpn».getLsbD 26
  let n31 := input.«io_in_bits_req_info_vpn».getLsbD 27
  let n32 := input.«io_in_bits_req_info_vpn».getLsbD 28
  let n33 := input.«io_in_bits_req_info_vpn».getLsbD 29
  let n34 := input.«io_in_bits_req_info_vpn».getLsbD 30
  let n35 := input.«io_in_bits_req_info_vpn».getLsbD 31
  let n36 := input.«io_in_bits_req_info_vpn».getLsbD 32
  let n37 := input.«io_in_bits_req_info_vpn».getLsbD 33
  let n38 := input.«io_in_bits_req_info_vpn».getLsbD 34
  let n39 := input.«io_in_bits_req_info_vpn».getLsbD 35
  let n40 := input.«io_in_bits_req_info_vpn».getLsbD 36
  let n41 := input.«io_in_bits_req_info_vpn».getLsbD 37
  let n2 := input.«io_mem_req_ready».getLsbD 0
  let n90 := n40 != n80
  let n92 := n4 != n44
  let n94 := n5 != n45
  let n96 := n21 != n61
  let n98 := n20 != n60
  let n100 := n19 != n59
  let n102 := n18 != n58
  let n104 := n17 != n57
  let n106 := n16 != n56
  let n108 := n15 != n55
  let n110 := n14 != n54
  let n112 := n13 != n53
  let n114 := n12 != n52
  let n116 := n11 != n51
  let n118 := n10 != n50
  let n120 := n9 != n49
  let n122 := n8 != n48
  let n124 := n6 != n46
  let n126 := n22 != n62
  let n128 := n23 != n63
  let n130 := n25 != n65
  let n132 := n24 != n64
  let n134 := n27 != n67
  let n136 := n26 != n66
  let n138 := n29 != n69
  let n140 := n28 != n68
  let n142 := n31 != n71
  let n144 := n30 != n70
  let n146 := n33 != n73
  let n148 := n32 != n72
  let n150 := n35 != n75
  let n152 := n34 != n74
  let n154 := n37 != n77
  let n156 := n36 != n76
  let n158 := n39 != n79
  let n160 := n38 != n78
  let n162 := n41 != n81
  let n167 := n7 != n47
  let n168 := n42 != n82
  let n169 := n43 != n83
  let n172 := n2 && n3
  let n278 := n89 || n88
  let n279 := n87 || n86
  let n280 := n85 || n84
  let n91 := !n90
  let n93 := !n92
  let n95 := !n94
  let n97 := !n96
  let n99 := !n98
  let n101 := !n100
  let n288 := n100 || n98
  let n103 := !n102
  let n105 := !n104
  let n287 := n104 || n102
  let n107 := !n106
  let n109 := !n108
  let n286 := n108 || n106
  let n111 := !n110
  let n113 := !n112
  let n285 := n112 || n110
  let n115 := !n114
  let n117 := !n116
  let n284 := n116 || n114
  let n119 := !n118
  let n121 := !n120
  let n283 := n120 || n118
  let n123 := !n122
  let n125 := !n124
  let n127 := !n126
  let n289 := n96 || n126
  let n129 := !n128
  let n131 := !n130
  let n133 := !n132
  let n290 := n128 || n132
  let n135 := !n134
  let n137 := !n136
  let n291 := n130 || n136
  let n139 := !n138
  let n141 := !n140
  let n292 := n134 || n140
  let n143 := !n142
  let n145 := !n144
  let n293 := n138 || n144
  let n147 := !n146
  let n149 := !n148
  let n294 := n142 || n148
  let n151 := !n150
  let n153 := !n152
  let n295 := n146 || n152
  let n155 := !n154
  let n157 := !n156
  let n296 := n150 || n156
  let n159 := !n158
  let n298 := n158 || n90
  let n161 := !n160
  let n297 := n154 || n160
  let n163 := !n162
  let n255 := n167 && n124
  let n282 := n167 || n122
  let n316 := n168 || n169
  let n281 := n278 || n279
  let n277 := n92 || n93
  let n269 := n97 && n98
  let n236 := n97 && n99
  let n270 := n101 && n102
  let n240 := n101 && n103
  let n271 := n105 && n106
  let n241 := n105 && n107
  let n272 := n109 && n110
  let n301 := n286 || n287
  let n245 := n109 && n111
  let n273 := n113 && n114
  let n246 := n113 && n115
  let n274 := n117 && n118
  let n300 := n284 || n285
  let n250 := n117 && n119
  let n275 := n121 && n122
  let n251 := n121 && n123
  let n257 := n167 && n125
  let n302 := n288 || n289
  let n235 := n129 && n127
  let n268 := n129 && n126
  let n267 := n131 && n132
  let n231 := n131 && n133
  let n266 := n135 && n136
  let n230 := n135 && n137
  let n303 := n290 || n291
  let n265 := n139 && n140
  let n226 := n139 && n141
  let n264 := n143 && n144
  let n225 := n143 && n145
  let n304 := n292 || n293
  let n263 := n147 && n148
  let n221 := n147 && n149
  let n262 := n151 && n152
  let n220 := n151 && n153
  let n305 := n294 || n295
  let n261 := n155 && n156
  let n216 := n155 && n157
  let n260 := n159 && n160
  let n307 := n298 || n162
  let n215 := n159 && n161
  let n306 := n296 || n297
  let n177 := n163 && n91
  let n259 := n163 && n90
  let n299 := n282 || n283
  let n171 := !n316
  let n164 := n281 || n280
  let n276 := n95 && n277
  let n239 := n96 || n269
  let n242 := n100 || n270
  let n244 := n104 || n271
  let n206 := n240 && n241
  let n247 := n108 || n272
  let n249 := n112 || n273
  let n207 := n245 && n246
  let n252 := n116 || n274
  let n254 := n120 || n275
  let n213 := n250 && n251
  let n309 := n301 || n302
  let n202 := n235 && n236
  let n237 := n128 || n268
  let n234 := n130 || n267
  let n232 := n134 || n266
  let n201 := n230 && n231
  let n229 := n138 || n265
  let n227 := n142 || n264
  let n197 := n225 && n226
  let n310 := n303 || n304
  let n224 := n146 || n263
  let n222 := n150 || n262
  let n196 := n220 && n221
  let n219 := n154 || n261
  let n217 := n158 || n260
  let n181 := n215 && n216
  let n311 := n305 || n306
  let n174 := n162 || n259
  let n308 := n299 || n300
  let n258 := n94 || n276
  let n238 := n235 && n239
  let n243 := n240 && n244
  let n248 := n245 && n249
  let n194 := n206 && n207
  let n253 := n250 && n254
  let n233 := n230 && n234
  let n188 := n201 && n202
  let n228 := n225 && n229
  let n223 := n220 && n224
  let n187 := n196 && n197
  let n218 := n215 && n219
  let n313 := n310 || n311
  let n312 := n308 || n309
  let n256 := n257 && n258
  let n205 := n237 || n238
  let n208 := n242 || n243
  let n210 := n247 || n248
  let n211 := n252 || n253
  let n203 := n232 || n233
  let n200 := n227 || n228
  let n198 := n222 || n223
  let n185 := n187 && n188
  let n179 := n217 || n218
  let n314 := n312 || n313
  let n214 := n255 || n256
  let n204 := n201 && n205
  let n209 := n206 && n210
  let n199 := n196 && n200
  let n315 := n314 || n307
  let n212 := n213 && n214
  let n191 := n203 || n204
  let n192 := n208 || n209
  let n189 := n198 || n199
  let n173 := !n315
  let n195 := n211 || n212
  let n190 := n187 && n191
  let n170 := n172 && n173
  let n193 := n194 && n195
  let n183 := n189 || n190
  let n165 := n170 && n171
  let n186 := n192 || n193
  let n166 := n164 || n165
  let n184 := n185 && n186
  let n182 := n183 || n184
  let n180 := n181 && n182
  let n178 := n179 || n180
  let n175 := n177 && n178
  let n176 := n174 || n175
  let n321 := !n176
  let n320 := n172 && n321
  let n317 := n320 && n171
  let n318 := !n317
  let n319 := n318 || n166
  let ev_p0_goal_join := if true && !n319 then RTL2Lean.Event.failed else .quiet
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{  }, #[ev_p0_goal_join], #[true]⟩)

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

def p0_goal_join_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_join_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_join_holds f
def p0_goal_join_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_join_holds (frameAt s inputs n)

end Model
