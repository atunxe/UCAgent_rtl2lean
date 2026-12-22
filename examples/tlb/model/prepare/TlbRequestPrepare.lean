import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «io_csr_hgatp_mode» : BitVec 4
  «io_csr_priv_imode» : BitVec 2
  «io_csr_priv_virt» : BitVec 1
  «io_csr_satp_mode» : BitVec 4
  «io_csr_vsatp_mode» : BitVec 4
  «io_req_bits_fullva» : BitVec 64
  «io_req_bits_vaddr» : BitVec 50
  «io_req_valid» : BitVec 1
  deriving Repr, Inhabited

structure Outputs where
  «io_resp_effectiveVa» : BitVec 64
  «io_resp_preFault_af» : BitVec 1
  «io_resp_preFault_gpf» : BitVec 1
  «io_resp_preFault_pf» : BitVec 1
  «io_resp_query_s2xlate» : BitVec 2
  «io_resp_query_vpn» : BitVec 38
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
  let n125 := input.«io_csr_hgatp_mode».getLsbD 0
  let n126 := input.«io_csr_hgatp_mode».getLsbD 1
  let n127 := input.«io_csr_hgatp_mode».getLsbD 2
  let n128 := input.«io_csr_hgatp_mode».getLsbD 3
  let n130 := input.«io_csr_priv_imode».getLsbD 0
  let n131 := input.«io_csr_priv_imode».getLsbD 1
  let n129 := input.«io_csr_priv_virt».getLsbD 0
  let n117 := input.«io_csr_satp_mode».getLsbD 0
  let n118 := input.«io_csr_satp_mode».getLsbD 1
  let n119 := input.«io_csr_satp_mode».getLsbD 2
  let n120 := input.«io_csr_satp_mode».getLsbD 3
  let n121 := input.«io_csr_vsatp_mode».getLsbD 0
  let n122 := input.«io_csr_vsatp_mode».getLsbD 1
  let n123 := input.«io_csr_vsatp_mode».getLsbD 2
  let n124 := input.«io_csr_vsatp_mode».getLsbD 3
  let n53 := input.«io_req_bits_fullva».getLsbD 0
  let n54 := input.«io_req_bits_fullva».getLsbD 1
  let n55 := input.«io_req_bits_fullva».getLsbD 2
  let n56 := input.«io_req_bits_fullva».getLsbD 3
  let n57 := input.«io_req_bits_fullva».getLsbD 4
  let n58 := input.«io_req_bits_fullva».getLsbD 5
  let n59 := input.«io_req_bits_fullva».getLsbD 6
  let n60 := input.«io_req_bits_fullva».getLsbD 7
  let n61 := input.«io_req_bits_fullva».getLsbD 8
  let n62 := input.«io_req_bits_fullva».getLsbD 9
  let n63 := input.«io_req_bits_fullva».getLsbD 10
  let n64 := input.«io_req_bits_fullva».getLsbD 11
  let n65 := input.«io_req_bits_fullva».getLsbD 12
  let n66 := input.«io_req_bits_fullva».getLsbD 13
  let n67 := input.«io_req_bits_fullva».getLsbD 14
  let n68 := input.«io_req_bits_fullva».getLsbD 15
  let n69 := input.«io_req_bits_fullva».getLsbD 16
  let n70 := input.«io_req_bits_fullva».getLsbD 17
  let n71 := input.«io_req_bits_fullva».getLsbD 18
  let n72 := input.«io_req_bits_fullva».getLsbD 19
  let n73 := input.«io_req_bits_fullva».getLsbD 20
  let n74 := input.«io_req_bits_fullva».getLsbD 21
  let n75 := input.«io_req_bits_fullva».getLsbD 22
  let n76 := input.«io_req_bits_fullva».getLsbD 23
  let n77 := input.«io_req_bits_fullva».getLsbD 24
  let n78 := input.«io_req_bits_fullva».getLsbD 25
  let n79 := input.«io_req_bits_fullva».getLsbD 26
  let n80 := input.«io_req_bits_fullva».getLsbD 27
  let n81 := input.«io_req_bits_fullva».getLsbD 28
  let n82 := input.«io_req_bits_fullva».getLsbD 29
  let n83 := input.«io_req_bits_fullva».getLsbD 30
  let n84 := input.«io_req_bits_fullva».getLsbD 31
  let n85 := input.«io_req_bits_fullva».getLsbD 32
  let n86 := input.«io_req_bits_fullva».getLsbD 33
  let n87 := input.«io_req_bits_fullva».getLsbD 34
  let n88 := input.«io_req_bits_fullva».getLsbD 35
  let n89 := input.«io_req_bits_fullva».getLsbD 36
  let n90 := input.«io_req_bits_fullva».getLsbD 37
  let n91 := input.«io_req_bits_fullva».getLsbD 38
  let n92 := input.«io_req_bits_fullva».getLsbD 39
  let n93 := input.«io_req_bits_fullva».getLsbD 40
  let n94 := input.«io_req_bits_fullva».getLsbD 41
  let n95 := input.«io_req_bits_fullva».getLsbD 42
  let n96 := input.«io_req_bits_fullva».getLsbD 43
  let n97 := input.«io_req_bits_fullva».getLsbD 44
  let n98 := input.«io_req_bits_fullva».getLsbD 45
  let n99 := input.«io_req_bits_fullva».getLsbD 46
  let n100 := input.«io_req_bits_fullva».getLsbD 47
  let n101 := input.«io_req_bits_fullva».getLsbD 48
  let n102 := input.«io_req_bits_fullva».getLsbD 49
  let n103 := input.«io_req_bits_fullva».getLsbD 50
  let n104 := input.«io_req_bits_fullva».getLsbD 51
  let n105 := input.«io_req_bits_fullva».getLsbD 52
  let n106 := input.«io_req_bits_fullva».getLsbD 53
  let n107 := input.«io_req_bits_fullva».getLsbD 54
  let n108 := input.«io_req_bits_fullva».getLsbD 55
  let n109 := input.«io_req_bits_fullva».getLsbD 56
  let n110 := input.«io_req_bits_fullva».getLsbD 57
  let n111 := input.«io_req_bits_fullva».getLsbD 58
  let n112 := input.«io_req_bits_fullva».getLsbD 59
  let n113 := input.«io_req_bits_fullva».getLsbD 60
  let n114 := input.«io_req_bits_fullva».getLsbD 61
  let n115 := input.«io_req_bits_fullva».getLsbD 62
  let n116 := input.«io_req_bits_fullva».getLsbD 63
  let n3 := input.«io_req_bits_vaddr».getLsbD 0
  let n4 := input.«io_req_bits_vaddr».getLsbD 1
  let n5 := input.«io_req_bits_vaddr».getLsbD 2
  let n6 := input.«io_req_bits_vaddr».getLsbD 3
  let n7 := input.«io_req_bits_vaddr».getLsbD 4
  let n8 := input.«io_req_bits_vaddr».getLsbD 5
  let n9 := input.«io_req_bits_vaddr».getLsbD 6
  let n10 := input.«io_req_bits_vaddr».getLsbD 7
  let n11 := input.«io_req_bits_vaddr».getLsbD 8
  let n12 := input.«io_req_bits_vaddr».getLsbD 9
  let n13 := input.«io_req_bits_vaddr».getLsbD 10
  let n14 := input.«io_req_bits_vaddr».getLsbD 11
  let n15 := input.«io_req_bits_vaddr».getLsbD 12
  let n16 := input.«io_req_bits_vaddr».getLsbD 13
  let n17 := input.«io_req_bits_vaddr».getLsbD 14
  let n18 := input.«io_req_bits_vaddr».getLsbD 15
  let n19 := input.«io_req_bits_vaddr».getLsbD 16
  let n20 := input.«io_req_bits_vaddr».getLsbD 17
  let n21 := input.«io_req_bits_vaddr».getLsbD 18
  let n22 := input.«io_req_bits_vaddr».getLsbD 19
  let n23 := input.«io_req_bits_vaddr».getLsbD 20
  let n24 := input.«io_req_bits_vaddr».getLsbD 21
  let n25 := input.«io_req_bits_vaddr».getLsbD 22
  let n26 := input.«io_req_bits_vaddr».getLsbD 23
  let n27 := input.«io_req_bits_vaddr».getLsbD 24
  let n28 := input.«io_req_bits_vaddr».getLsbD 25
  let n29 := input.«io_req_bits_vaddr».getLsbD 26
  let n30 := input.«io_req_bits_vaddr».getLsbD 27
  let n31 := input.«io_req_bits_vaddr».getLsbD 28
  let n32 := input.«io_req_bits_vaddr».getLsbD 29
  let n33 := input.«io_req_bits_vaddr».getLsbD 30
  let n34 := input.«io_req_bits_vaddr».getLsbD 31
  let n35 := input.«io_req_bits_vaddr».getLsbD 32
  let n36 := input.«io_req_bits_vaddr».getLsbD 33
  let n37 := input.«io_req_bits_vaddr».getLsbD 34
  let n38 := input.«io_req_bits_vaddr».getLsbD 35
  let n39 := input.«io_req_bits_vaddr».getLsbD 36
  let n40 := input.«io_req_bits_vaddr».getLsbD 37
  let n41 := input.«io_req_bits_vaddr».getLsbD 38
  let n42 := input.«io_req_bits_vaddr».getLsbD 39
  let n43 := input.«io_req_bits_vaddr».getLsbD 40
  let n44 := input.«io_req_bits_vaddr».getLsbD 41
  let n45 := input.«io_req_bits_vaddr».getLsbD 42
  let n46 := input.«io_req_bits_vaddr».getLsbD 43
  let n47 := input.«io_req_bits_vaddr».getLsbD 44
  let n48 := input.«io_req_bits_vaddr».getLsbD 45
  let n49 := input.«io_req_bits_vaddr».getLsbD 46
  let n50 := input.«io_req_bits_vaddr».getLsbD 47
  let n51 := input.«io_req_bits_vaddr».getLsbD 48
  let n52 := input.«io_req_bits_vaddr».getLsbD 49
  let n2 := input.«io_req_valid».getLsbD 0
  let n137 := !n120
  let n138 := !n117
  let n139 := !n131
  let n140 := !n130
  let n141 := !n125
  let n142 := !n128
  let n143 := !n124
  let n144 := !n121
  let n163 := n91 != n92
  let n164 := n91 != n93
  let n165 := n91 != n94
  let n166 := n91 != n95
  let n167 := n91 != n96
  let n168 := n91 != n97
  let n169 := n91 != n98
  let n170 := n91 != n99
  let n171 := n91 != n100
  let n172 := n91 != n101
  let n173 := n91 != n102
  let n174 := n91 != n103
  let n175 := n91 != n104
  let n176 := n91 != n105
  let n177 := n91 != n106
  let n178 := n91 != n107
  let n179 := n91 != n108
  let n180 := n91 != n109
  let n181 := n91 != n110
  let n182 := n91 != n111
  let n183 := n91 != n112
  let n184 := n91 != n113
  let n185 := n91 != n114
  let n186 := n91 != n115
  let n187 := n91 != n116
  let n188 := n100 != n101
  let n189 := n100 != n102
  let n190 := n100 != n103
  let n191 := n100 != n104
  let n192 := n100 != n105
  let n193 := n100 != n106
  let n194 := n100 != n107
  let n195 := n100 != n108
  let n196 := n100 != n109
  let n197 := n100 != n110
  let n198 := n100 != n111
  let n199 := n100 != n112
  let n200 := n100 != n113
  let n201 := n100 != n114
  let n202 := n100 != n115
  let n203 := n100 != n116
  let n222 := !n129
  let n232 := n94 || n95
  let n233 := n96 || n97
  let n234 := n98 || n99
  let n235 := n100 || n101
  let n236 := n102 || n103
  let n237 := n104 || n105
  let n238 := n106 || n107
  let n239 := n108 || n109
  let n240 := n110 || n111
  let n241 := n112 || n113
  let n242 := n114 || n115
  let n253 := n103 || n104
  let n254 := n105 || n106
  let n255 := n107 || n108
  let n256 := n109 || n110
  let n257 := n111 || n112
  let n258 := n113 || n114
  let n259 := n115 || n116
  let n308 := n125 || n126
  let n313 := n121 || n122
  let n318 := n117 || n118
  let n320 := n101 || n102
  let n321 := n127 || n128
  let n322 := n123 || n124
  let n316 := n119 || n137
  let n315 := n138 || n118
  let n220 := n140 || n139
  let n305 := n141 || n126
  let n306 := n127 || n142
  let n311 := n123 || n143
  let n310 := n144 || n122
  let n266 := n163 || n164
  let n267 := n165 || n166
  let n268 := n167 || n168
  let n269 := n169 || n170
  let n270 := n171 || n172
  let n271 := n173 || n174
  let n272 := n175 || n176
  let n273 := n177 || n178
  let n274 := n179 || n180
  let n275 := n181 || n182
  let n276 := n183 || n184
  let n277 := n185 || n186
  let n289 := n188 || n189
  let n290 := n190 || n191
  let n291 := n192 || n193
  let n292 := n194 || n195
  let n293 := n196 || n197
  let n294 := n198 || n199
  let n295 := n200 || n201
  let n296 := n202 || n203
  let n243 := n232 || n233
  let n244 := n234 || n235
  let n245 := n236 || n237
  let n246 := n238 || n239
  let n247 := n240 || n241
  let n248 := n242 || n116
  let n260 := n253 || n254
  let n227 := n254 || n255
  let n261 := n255 || n256
  let n229 := n256 || n257
  let n262 := n257 || n258
  let n230 := n258 || n259
  let n226 := n320 || n253
  let n224 := n308 || n321
  let n223 := n313 || n322
  let n319 := n318 || n316
  let n317 := n315 || n316
  let n307 := n305 || n306
  let n309 := n308 || n306
  let n314 := n313 || n311
  let n312 := n310 || n311
  let n278 := n266 || n267
  let n279 := n268 || n269
  let n280 := n270 || n271
  let n281 := n272 || n273
  let n282 := n274 || n275
  let n283 := n276 || n277
  let n297 := n289 || n290
  let n298 := n291 || n292
  let n299 := n293 || n294
  let n300 := n295 || n296
  let n249 := n243 || n244
  let n250 := n245 || n246
  let n251 := n247 || n248
  let n263 := n260 || n261
  let n264 := n262 || n259
  let n231 := n229 || n230
  let n228 := n226 || n227
  let n323 := !n224
  let n225 := n223 && n224
  let n324 := !n223
  let n160 := !n319
  let n161 := !n317
  let n151 := !n307
  let n154 := !n309
  let n155 := !n314
  let n156 := !n312
  let n284 := n278 || n279
  let n285 := n280 || n281
  let n286 := n282 || n283
  let n301 := n297 || n298
  let n302 := n299 || n300
  let n252 := n249 || n250
  let n265 := n263 || n264
  let n205 := n228 || n231
  let n327 := if n223 then n323 else false
  let n329 := if n225 then true else n324
  let n162 := n160 || n161
  let n153 := n155 || n156
  let n287 := n284 || n285
  let n288 := n286 || n187
  let n303 := n301 || n302
  let n207 := n252 || n251
  let n328 := if n225 then true else n327
  let n133 := if n129 then n329 else false
  let n221 := n222 && n162
  let n150 := n153 || n154
  let n213 := n287 || n288
  let n208 := n154 && n207
  let n132 := if n129 then n328 else false
  let n145 := !n133
  let n157 := n221 && n220
  let n152 := n150 || n151
  let n214 := n160 && n213
  let n215 := n155 && n213
  let n210 := if n307 then n208 else n265
  let n146 := !n132
  let n148 := n132 && n133
  let n218 := n132 || n145
  let n219 := n129 && n152
  let n325 := if n317 then n214 else n303
  let n326 := if n312 then n215 else n303
  let n304 := n146 || n133
  let n212 := !n218
  let n158 := n219 && n220
  let n147 := !n304
  let n159 := n157 || n158
  let n149 := n147 || n148
  let n206 := !n159
  let n211 := n2 && n159
  let n217 := if n149 then n326 else n325
  let n204 := n2 && n206
  let n209 := n211 && n212
  let n216 := n211 && n218
  let n136 := n204 && n205
  let n135 := n209 && n210
  let n134 := n216 && n217
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{ «io_resp_effectiveVa» := BitVec.ofNat _ (RTL2Lean.pack [n53, n54, n55, n56, n57, n58, n59, n60, n61, n62, n63, n64, n65, n66, n67, n68, n69, n70, n71, n72, n73, n74, n75, n76, n77, n78, n79, n80, n81, n82, n83, n84, n85, n86, n87, n88, n89, n90, n91, n92, n93, n94, n95, n96, n97, n98, n99, n100, n101, n102, n103, n104, n105, n106, n107, n108, n109, n110, n111, n112, n113, n114, n115, n116]), «io_resp_preFault_af» := BitVec.ofNat _ (RTL2Lean.pack [n136]), «io_resp_preFault_gpf» := BitVec.ofNat _ (RTL2Lean.pack [n135]), «io_resp_preFault_pf» := BitVec.ofNat _ (RTL2Lean.pack [n134]), «io_resp_query_s2xlate» := BitVec.ofNat _ (RTL2Lean.pack [n132, n133]), «io_resp_query_vpn» := BitVec.ofNat _ (RTL2Lean.pack [n15, n16, n17, n18, n19, n20, n21, n22, n23, n24, n25, n26, n27, n28, n29, n30, n31, n32, n33, n34, n35, n36, n37, n38, n39, n40, n41, n42, n43, n44, n45, n46, n47, n48, n49, n50, n51, n52]) }, #[], #[]⟩)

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
