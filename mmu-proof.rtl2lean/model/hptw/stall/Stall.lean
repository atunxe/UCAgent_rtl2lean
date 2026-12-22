import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «io_mem_mask» : BitVec 1
  «io_mem_req_ready» : BitVec 1
  «io_req_valid» : BitVec 1
  «io_sfence_valid» : BitVec 1
  «reset» : BitVec 1
  deriving Repr, Inhabited

structure Outputs where
  «io_mem_req_bits_addr» : BitVec 48
  «io_mem_req_valid» : BitVec 1
  «io_req_ready» : BitVec 1
  deriving Repr, Inhabited

structure State where
  regs : BitVec 197

structure Frame where
  outputs : Outputs
  events : Array RTL2Lean.Event
  enabledAssertions : Array Bool
  deriving Repr, Inhabited

def initialState (unconstrained : BitVec 197 := 0) : State :=
  { regs := (unconstrained &&& BitVec.ofNat _ 0x1ffffffffffffffffffffffffffdfffffffffffffffdffffff) }

def init (state : State) : Prop :=
  (state.regs &&& BitVec.ofNat _ 0x20000000000000002000000) = BitVec.ofNat _ 0x0

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
private def evaluate (clockEdge : Bool) (state : State) (input : Inputs) : State × Frame :=
  let n5 := input.«io_mem_mask».getLsbD 0
  let n6 := input.«io_mem_req_ready».getLsbD 0
  let n4 := input.«io_req_valid».getLsbD 0
  let n7 := input.«io_sfence_valid».getLsbD 0
  let n3 := input.«reset».getLsbD 0
  let n55 := state.regs.getLsbD 0
  let n56 := state.regs.getLsbD 1
  let n57 := state.regs.getLsbD 2
  let n58 := state.regs.getLsbD 3
  let n59 := state.regs.getLsbD 4
  let n60 := state.regs.getLsbD 5
  let n61 := state.regs.getLsbD 6
  let n62 := state.regs.getLsbD 7
  let n63 := state.regs.getLsbD 8
  let n64 := state.regs.getLsbD 9
  let n65 := state.regs.getLsbD 10
  let n66 := state.regs.getLsbD 11
  let n67 := state.regs.getLsbD 12
  let n68 := state.regs.getLsbD 13
  let n69 := state.regs.getLsbD 14
  let n70 := state.regs.getLsbD 15
  let n71 := state.regs.getLsbD 16
  let n72 := state.regs.getLsbD 17
  let n73 := state.regs.getLsbD 18
  let n74 := state.regs.getLsbD 19
  let n75 := state.regs.getLsbD 20
  let n76 := state.regs.getLsbD 21
  let n77 := state.regs.getLsbD 22
  let n78 := state.regs.getLsbD 23
  let n79 := state.regs.getLsbD 24
  let n81 := state.regs.getLsbD 25
  let n102 := state.regs.getLsbD 26
  let n104 := state.regs.getLsbD 27
  let n106 := state.regs.getLsbD 28
  let n108 := state.regs.getLsbD 29
  let n110 := state.regs.getLsbD 30
  let n112 := state.regs.getLsbD 31
  let n114 := state.regs.getLsbD 32
  let n116 := state.regs.getLsbD 33
  let n118 := state.regs.getLsbD 34
  let n120 := state.regs.getLsbD 35
  let n122 := state.regs.getLsbD 36
  let n124 := state.regs.getLsbD 37
  let n126 := state.regs.getLsbD 38
  let n128 := state.regs.getLsbD 39
  let n130 := state.regs.getLsbD 40
  let n132 := state.regs.getLsbD 41
  let n134 := state.regs.getLsbD 42
  let n136 := state.regs.getLsbD 43
  let n138 := state.regs.getLsbD 44
  let n140 := state.regs.getLsbD 45
  let n142 := state.regs.getLsbD 46
  let n144 := state.regs.getLsbD 47
  let n146 := state.regs.getLsbD 48
  let n148 := state.regs.getLsbD 49
  let n150 := state.regs.getLsbD 50
  let n152 := state.regs.getLsbD 51
  let n154 := state.regs.getLsbD 52
  let n156 := state.regs.getLsbD 53
  let n158 := state.regs.getLsbD 54
  let n160 := state.regs.getLsbD 55
  let n162 := state.regs.getLsbD 56
  let n164 := state.regs.getLsbD 57
  let n166 := state.regs.getLsbD 58
  let n168 := state.regs.getLsbD 59
  let n170 := state.regs.getLsbD 60
  let n172 := state.regs.getLsbD 61
  let n174 := state.regs.getLsbD 62
  let n176 := state.regs.getLsbD 63
  let n178 := state.regs.getLsbD 64
  let n180 := state.regs.getLsbD 65
  let n182 := state.regs.getLsbD 66
  let n184 := state.regs.getLsbD 67
  let n186 := state.regs.getLsbD 68
  let n188 := state.regs.getLsbD 69
  let n190 := state.regs.getLsbD 70
  let n192 := state.regs.getLsbD 71
  let n194 := state.regs.getLsbD 72
  let n196 := state.regs.getLsbD 73
  let n198 := state.regs.getLsbD 74
  let n200 := state.regs.getLsbD 75
  let n202 := state.regs.getLsbD 76
  let n204 := state.regs.getLsbD 77
  let n206 := state.regs.getLsbD 78
  let n208 := state.regs.getLsbD 79
  let n210 := state.regs.getLsbD 80
  let n212 := state.regs.getLsbD 81
  let n214 := state.regs.getLsbD 82
  let n216 := state.regs.getLsbD 83
  let n218 := state.regs.getLsbD 84
  let n220 := state.regs.getLsbD 85
  let n222 := state.regs.getLsbD 86
  let n224 := state.regs.getLsbD 87
  let n226 := state.regs.getLsbD 88
  let n228 := state.regs.getLsbD 89
  let n230 := state.regs.getLsbD 90
  let n232 := state.regs.getLsbD 91
  let n234 := state.regs.getLsbD 92
  let n236 := state.regs.getLsbD 93
  let n238 := state.regs.getLsbD 94
  let n240 := state.regs.getLsbD 95
  let n242 := state.regs.getLsbD 96
  let n244 := state.regs.getLsbD 97
  let n246 := state.regs.getLsbD 98
  let n248 := state.regs.getLsbD 99
  let n249 := state.regs.getLsbD 100
  let n251 := state.regs.getLsbD 101
  let n253 := state.regs.getLsbD 102
  let n255 := state.regs.getLsbD 103
  let n257 := state.regs.getLsbD 104
  let n259 := state.regs.getLsbD 105
  let n261 := state.regs.getLsbD 106
  let n263 := state.regs.getLsbD 107
  let n265 := state.regs.getLsbD 108
  let n267 := state.regs.getLsbD 109
  let n269 := state.regs.getLsbD 110
  let n270 := state.regs.getLsbD 111
  let n272 := state.regs.getLsbD 112
  let n274 := state.regs.getLsbD 113
  let n276 := state.regs.getLsbD 114
  let n278 := state.regs.getLsbD 115
  let n280 := state.regs.getLsbD 116
  let n282 := state.regs.getLsbD 117
  let n284 := state.regs.getLsbD 118
  let n286 := state.regs.getLsbD 119
  let n288 := state.regs.getLsbD 120
  let n290 := state.regs.getLsbD 121
  let n291 := state.regs.getLsbD 122
  let n293 := state.regs.getLsbD 123
  let n295 := state.regs.getLsbD 124
  let n297 := state.regs.getLsbD 125
  let n299 := state.regs.getLsbD 126
  let n301 := state.regs.getLsbD 127
  let n303 := state.regs.getLsbD 128
  let n305 := state.regs.getLsbD 129
  let n307 := state.regs.getLsbD 130
  let n308 := state.regs.getLsbD 131
  let n309 := state.regs.getLsbD 132
  let n311 := state.regs.getLsbD 133
  let n313 := state.regs.getLsbD 134
  let n315 := state.regs.getLsbD 135
  let n317 := state.regs.getLsbD 136
  let n319 := state.regs.getLsbD 137
  let n321 := state.regs.getLsbD 138
  let n323 := state.regs.getLsbD 139
  let n325 := state.regs.getLsbD 140
  let n327 := state.regs.getLsbD 141
  let n329 := state.regs.getLsbD 142
  let n330 := state.regs.getLsbD 143
  let n332 := state.regs.getLsbD 144
  let n334 := state.regs.getLsbD 145
  let n336 := state.regs.getLsbD 146
  let n338 := state.regs.getLsbD 147
  let n340 := state.regs.getLsbD 148
  let n342 := state.regs.getLsbD 149
  let n344 := state.regs.getLsbD 150
  let n346 := state.regs.getLsbD 151
  let n348 := state.regs.getLsbD 152
  let n350 := state.regs.getLsbD 153
  let n351 := state.regs.getLsbD 154
  let n353 := state.regs.getLsbD 155
  let n355 := state.regs.getLsbD 156
  let n357 := state.regs.getLsbD 157
  let n359 := state.regs.getLsbD 158
  let n361 := state.regs.getLsbD 159
  let n363 := state.regs.getLsbD 160
  let n365 := state.regs.getLsbD 161
  let n367 := state.regs.getLsbD 162
  let n369 := state.regs.getLsbD 163
  let n371 := state.regs.getLsbD 164
  let n372 := state.regs.getLsbD 165
  let n374 := state.regs.getLsbD 166
  let n376 := state.regs.getLsbD 167
  let n378 := state.regs.getLsbD 168
  let n380 := state.regs.getLsbD 169
  let n382 := state.regs.getLsbD 170
  let n384 := state.regs.getLsbD 171
  let n385 := state.regs.getLsbD 172
  let n386 := state.regs.getLsbD 173
  let n387 := state.regs.getLsbD 174
  let n388 := state.regs.getLsbD 175
  let n389 := state.regs.getLsbD 176
  let n390 := state.regs.getLsbD 177
  let n391 := state.regs.getLsbD 178
  let n392 := state.regs.getLsbD 179
  let n393 := state.regs.getLsbD 180
  let n394 := state.regs.getLsbD 181
  let n395 := state.regs.getLsbD 182
  let n396 := state.regs.getLsbD 183
  let n397 := state.regs.getLsbD 184
  let n398 := state.regs.getLsbD 185
  let n399 := state.regs.getLsbD 186
  let n957 := state.regs.getLsbD 187
  let n959 := state.regs.getLsbD 188
  let n961 := state.regs.getLsbD 189
  let n963 := state.regs.getLsbD 190
  let n965 := state.regs.getLsbD 191
  let n967 := state.regs.getLsbD 192
  let n969 := state.regs.getLsbD 193
  let n971 := state.regs.getLsbD 194
  let n973 := state.regs.getLsbD 195
  let n975 := state.regs.getLsbD 196
  let n8 := if n3 then true else n975
  let n83 := if n3 then false else n957
  let n85 := if n3 then false else n959
  let n87 := if n3 then true else n961
  let n89 := if n3 then true else n963
  let n91 := if n3 then true else n965
  let n93 := if n3 then true else n967
  let n95 := if n3 then true else n969
  let n97 := if n3 then true else n971
  let n99 := if n3 then true else n973
  let n403 := if n226 then n124 else false
  let n408 := !n7
  let n442 := !n102
  let n444 := !n5
  let n451 := if n226 then n104 else false
  let n469 := if n226 then n224 else false
  let n473 := if n226 then n108 else false
  let n548 := if n226 then n116 else false
  let n549 := if n226 then n112 else false
  let n550 := if n226 then n114 else false
  let n559 := if n226 then n106 else false
  let n560 := if n226 then n110 else false
  let n566 := n249 || n270
  let n613 := if n226 then n190 else false
  let n614 := if n226 then n192 else false
  let n616 := if n226 then n194 else false
  let n617 := if n226 then n196 else false
  let n619 := if n226 then n198 else false
  let n620 := if n226 then n200 else false
  let n622 := if n226 then n202 else false
  let n623 := if n226 then n204 else false
  let n628 := if n226 then n220 else false
  let n629 := if n226 then n222 else false
  let n631 := if n226 then n206 else false
  let n632 := if n226 then n208 else false
  let n634 := if n226 then n210 else false
  let n635 := if n226 then n212 else false
  let n637 := if n226 then n214 else false
  let n638 := if n226 then n216 else false
  let n641 := if n226 then n218 else false
  let n643 := if n226 then n122 else false
  let n647 := if n226 then n130 else false
  let n648 := if n226 then n132 else false
  let n655 := if n226 then n134 else false
  let n657 := if n226 then n154 else false
  let n658 := if n226 then n156 else false
  let n660 := if n226 then n158 else false
  let n661 := if n226 then n160 else false
  let n663 := if n226 then n162 else false
  let n664 := if n226 then n164 else false
  let n666 := if n226 then n166 else false
  let n667 := if n226 then n168 else false
  let n672 := if n226 then n170 else false
  let n678 := if n226 then n136 else false
  let n680 := if n226 then n138 else false
  let n681 := if n226 then n140 else false
  let n683 := if n226 then n142 else false
  let n684 := if n226 then n144 else false
  let n686 := if n226 then n146 else false
  let n687 := if n226 then n148 else false
  let n689 := if n226 then n150 else false
  let n690 := if n226 then n152 else false
  let n695 := if n226 then n118 else false
  let n696 := if n226 then n120 else false
  let n697 := if n226 then n126 else false
  let n698 := if n226 then n128 else false
  let n701 := !n6
  let n702 := !n3
  let n844 := if n226 then n172 else false
  let n845 := if n226 then n174 else false
  let n846 := if n226 then n176 else false
  let n847 := if n226 then n178 else false
  let n848 := if n226 then n180 else false
  let n849 := if n226 then n182 else false
  let n850 := if n226 then n184 else false
  let n851 := if n226 then n186 else false
  let n852 := if n226 then n188 else false
  let n429 := !n8
  let n438 := n8 && n4
  let n526 := n7 || n83
  let n432 := !n85
  let n443 := !n89
  let n447 := n91 && n102
  let n561 := !n91
  let n402 := !n93
  let n401 := !n95
  let n562 := !n97
  let n712 := if n97 then n313 else n311
  let n713 := if n97 then n317 else n315
  let n715 := if n97 then n315 else n313
  let n716 := if n97 then n319 else n317
  let n718 := if n97 then n321 else n319
  let n720 := if n97 then n323 else n321
  let n722 := if n97 then n325 else n323
  let n724 := if n97 then n327 else n325
  let n726 := if n97 then n329 else n327
  let n728 := if n97 then n332 else n329
  let n730 := if n97 then n334 else n332
  let n732 := if n97 then n336 else n334
  let n734 := if n97 then n338 else n336
  let n736 := if n97 then n340 else n338
  let n738 := if n97 then n342 else n340
  let n740 := if n97 then n344 else n342
  let n742 := if n97 then n346 else n344
  let n744 := if n97 then n348 else n346
  let n746 := if n97 then n350 else n348
  let n748 := if n97 then n353 else n350
  let n750 := if n97 then n355 else n353
  let n752 := if n97 then n357 else n355
  let n754 := if n97 then n359 else n357
  let n756 := if n97 then n361 else n359
  let n758 := if n97 then n363 else n361
  let n760 := if n97 then n365 else n363
  let n762 := if n97 then n367 else n365
  let n764 := if n97 then n369 else n367
  let n766 := if n97 then n371 else n369
  let n768 := if n97 then n374 else n371
  let n770 := if n97 then n376 else n374
  let n772 := if n97 then n378 else n376
  let n774 := if n97 then n380 else n378
  let n776 := if n97 then n382 else n380
  let n778 := if n97 then n384 else n382
  let n400 := !n99
  let n456 := n97 && n99
  let n627 := n97 || n99
  let n404 := !n403
  let n544 := !n451
  let n543 := !n549
  let n538 := !n550
  let n547 := n549 || n550
  let n472 := !n559
  let n551 := n559 || n560
  let n615 := n613 || n614
  let n618 := n616 || n617
  let n621 := n619 || n620
  let n624 := n622 || n623
  let n556 := n628 || n629
  let n558 := n628 && n629
  let n633 := n631 || n632
  let n636 := n634 || n635
  let n639 := n637 || n638
  let n650 := n643 || n403
  let n649 := n647 || n648
  let n659 := n657 || n658
  let n662 := n660 || n661
  let n665 := n663 || n664
  let n668 := n666 || n667
  let n679 := n655 || n678
  let n682 := n680 || n681
  let n685 := n683 || n684
  let n688 := n686 || n687
  let n669 := n689 || n690
  let n645 := n695 || n696
  let n652 := n697 || n698
  let n705 := n702 && n228
  let n709 := n81 && n702
  let n711 := n702 && n408
  let n430 := n429 && n102
  let n445 := n429 && n85
  let n92 := if n438 then false else n93
  let n94 := if n438 then true else n95
  let n103 := if n438 then false else n104
  let n105 := if n438 then false else n106
  let n107 := if n438 then false else n108
  let n109 := if n438 then false else n110
  let n111 := if n438 then false else n112
  let n113 := if n438 then false else n114
  let n115 := if n438 then false else n116
  let n117 := if n438 then false else n118
  let n119 := if n438 then false else n120
  let n121 := if n438 then false else n122
  let n123 := if n438 then false else n124
  let n125 := if n438 then false else n126
  let n127 := if n438 then false else n128
  let n129 := if n438 then false else n130
  let n131 := if n438 then false else n132
  let n133 := if n438 then false else n134
  let n135 := if n438 then false else n136
  let n137 := if n438 then false else n138
  let n139 := if n438 then false else n140
  let n141 := if n438 then false else n142
  let n143 := if n438 then false else n144
  let n145 := if n438 then false else n146
  let n147 := if n438 then false else n148
  let n149 := if n438 then false else n150
  let n151 := if n438 then false else n152
  let n153 := if n438 then false else n154
  let n155 := if n438 then false else n156
  let n157 := if n438 then false else n158
  let n159 := if n438 then false else n160
  let n161 := if n438 then false else n162
  let n163 := if n438 then false else n164
  let n165 := if n438 then false else n166
  let n167 := if n438 then false else n168
  let n169 := if n438 then false else n170
  let n171 := if n438 then false else n172
  let n173 := if n438 then false else n174
  let n175 := if n438 then false else n176
  let n177 := if n438 then false else n178
  let n179 := if n438 then false else n180
  let n181 := if n438 then false else n182
  let n183 := if n438 then false else n184
  let n185 := if n438 then false else n186
  let n187 := if n438 then false else n188
  let n189 := if n438 then false else n190
  let n191 := if n438 then false else n192
  let n193 := if n438 then false else n194
  let n195 := if n438 then false else n196
  let n197 := if n438 then false else n198
  let n199 := if n438 then false else n200
  let n201 := if n438 then false else n202
  let n203 := if n438 then false else n204
  let n205 := if n438 then false else n206
  let n207 := if n438 then false else n208
  let n209 := if n438 then false else n210
  let n211 := if n438 then false else n212
  let n213 := if n438 then false else n214
  let n215 := if n438 then false else n216
  let n217 := if n438 then false else n218
  let n219 := if n438 then false else n220
  let n221 := if n438 then false else n222
  let n223 := if n438 then false else n224
  let n225 := if n438 then false else n226
  let n229 := if n438 then false else n230
  let n231 := if n438 then false else n232
  let n233 := if n438 then false else n234
  let n235 := if n438 then false else n236
  let n237 := if n438 then false else n238
  let n239 := if n438 then false else n240
  let n241 := if n438 then false else n242
  let n243 := if n438 then false else n244
  let n245 := if n438 then false else n246
  let n247 := if n438 then false else n248
  let n250 := if n438 then false else n251
  let n252 := if n438 then false else n253
  let n254 := if n438 then false else n255
  let n256 := if n438 then false else n257
  let n258 := if n438 then false else n259
  let n260 := if n438 then false else n261
  let n262 := if n438 then false else n263
  let n264 := if n438 then false else n265
  let n266 := if n438 then false else n267
  let n268 := if n438 then false else n269
  let n271 := if n438 then false else n272
  let n273 := if n438 then false else n274
  let n275 := if n438 then false else n276
  let n277 := if n438 then false else n278
  let n279 := if n438 then false else n280
  let n281 := if n438 then false else n282
  let n283 := if n438 then false else n284
  let n285 := if n438 then false else n286
  let n287 := if n438 then false else n288
  let n289 := if n438 then false else n290
  let n292 := if n438 then false else n293
  let n294 := if n438 then false else n295
  let n296 := if n438 then false else n297
  let n298 := if n438 then false else n299
  let n300 := if n438 then false else n301
  let n302 := if n438 then false else n303
  let n304 := if n438 then false else n305
  let n306 := if n438 then false else n307
  let n405 := !n438
  let n439 := n8 && n438
  let n855 := if n438 then false else n97
  let n856 := if n438 then true else n99
  let n857 := if n438 then false else n311
  let n858 := if n438 then false else n313
  let n859 := if n438 then false else n315
  let n860 := if n438 then false else n317
  let n861 := if n438 then false else n319
  let n862 := if n438 then false else n321
  let n863 := if n438 then false else n323
  let n864 := if n438 then false else n325
  let n865 := if n438 then false else n327
  let n866 := if n438 then false else n329
  let n867 := if n438 then false else n332
  let n868 := if n438 then false else n334
  let n869 := if n438 then false else n336
  let n870 := if n438 then false else n338
  let n871 := if n438 then false else n340
  let n872 := if n438 then false else n342
  let n873 := if n438 then false else n344
  let n874 := if n438 then false else n346
  let n875 := if n438 then false else n348
  let n876 := if n438 then false else n350
  let n877 := if n438 then false else n353
  let n878 := if n438 then false else n355
  let n879 := if n438 then false else n357
  let n880 := if n438 then false else n359
  let n881 := if n438 then false else n361
  let n882 := if n438 then false else n363
  let n883 := if n438 then false else n365
  let n884 := if n438 then false else n367
  let n885 := if n438 then false else n369
  let n886 := if n438 then false else n371
  let n887 := if n438 then false else n374
  let n888 := if n438 then false else n376
  let n889 := if n438 then false else n378
  let n890 := if n438 then false else n380
  let n891 := if n438 then false else n382
  let n892 := if n438 then false else n384
  let n412 := !n526
  let n441 := n443 && n444
  let n479 := n561 || n85
  let n565 := n402 || n95
  let n564 := n93 || n401
  let n563 := n562 || n99
  let n714 := if n99 then n713 else n712
  let n717 := if n99 then n716 else n715
  let n719 := if n99 then n718 else n713
  let n721 := if n99 then n720 else n716
  let n723 := if n99 then n722 else n718
  let n725 := if n99 then n724 else n720
  let n727 := if n99 then n726 else n722
  let n729 := if n99 then n728 else n724
  let n731 := if n99 then n730 else n726
  let n733 := if n99 then n732 else n728
  let n735 := if n99 then n734 else n730
  let n737 := if n99 then n736 else n732
  let n739 := if n99 then n738 else n734
  let n741 := if n99 then n740 else n736
  let n743 := if n99 then n742 else n738
  let n745 := if n99 then n744 else n740
  let n747 := if n99 then n746 else n742
  let n749 := if n99 then n748 else n744
  let n751 := if n99 then n750 else n746
  let n753 := if n99 then n752 else n748
  let n755 := if n99 then n754 else n750
  let n757 := if n99 then n756 else n752
  let n759 := if n99 then n758 else n754
  let n761 := if n99 then n760 else n756
  let n763 := if n99 then n762 else n758
  let n765 := if n99 then n764 else n760
  let n767 := if n99 then n766 else n762
  let n769 := if n99 then n768 else n764
  let n771 := if n99 then n770 else n766
  let n773 := if n99 then n772 else n768
  let n775 := if n99 then n774 else n770
  let n777 := if n99 then n776 else n772
  let n779 := if n99 then n778 else n774
  let n525 := n400 != n97
  let n646 := n97 || n400
  let n454 := !n627
  let n644 := n643 || n404
  let n545 := n547 || n548
  let n474 := n472 && n473
  let n468 := n551 || n473
  let n625 := n615 || n618
  let n626 := n621 || n624
  let n640 := n633 || n636
  let n642 := n639 || n641
  let n671 := n662 || n665
  let n673 := n668 || n672
  let n691 := n679 || n682
  let n692 := n685 || n688
  let n670 := n669 || n659
  let n651 := n645 || n650
  let n653 := n652 || n649
  let n708 := n709 && n408
  let n410 := !n430
  let n418 := n430 || n87
  let n527 := n83 || n430
  let n531 := n7 || n430
  let n968 := if n3 then true else n92
  let n970 := if n3 then true else n94
  let n425 := n405 && n91
  let n415 := !n439
  let n853 := if n8 then n855 else n97
  let n854 := if n8 then n856 else n99
  let n310 := if n8 then n857 else n311
  let n312 := if n8 then n858 else n313
  let n314 := if n8 then n859 else n315
  let n316 := if n8 then n860 else n317
  let n318 := if n8 then n861 else n319
  let n320 := if n8 then n862 else n321
  let n322 := if n8 then n863 else n323
  let n324 := if n8 then n864 else n325
  let n326 := if n8 then n865 else n327
  let n328 := if n8 then n866 else n329
  let n331 := if n8 then n867 else n332
  let n333 := if n8 then n868 else n334
  let n335 := if n8 then n869 else n336
  let n337 := if n8 then n870 else n338
  let n339 := if n8 then n871 else n340
  let n341 := if n8 then n872 else n342
  let n343 := if n8 then n873 else n344
  let n345 := if n8 then n874 else n346
  let n347 := if n8 then n875 else n348
  let n349 := if n8 then n876 else n350
  let n352 := if n8 then n877 else n353
  let n354 := if n8 then n878 else n355
  let n356 := if n8 then n879 else n357
  let n358 := if n8 then n880 else n359
  let n360 := if n8 then n881 else n361
  let n362 := if n8 then n882 else n363
  let n364 := if n8 then n883 else n365
  let n366 := if n8 then n884 else n367
  let n368 := if n8 then n885 else n369
  let n370 := if n8 then n886 else n371
  let n373 := if n8 then n887 else n374
  let n375 := if n8 then n888 else n376
  let n377 := if n8 then n889 else n378
  let n379 := if n8 then n890 else n380
  let n381 := if n8 then n891 else n382
  let n383 := if n8 then n892 else n384
  let n440 := n441 && n442
  let n477 := n429 && n479
  let n825 := if n565 then n230 else n232
  let n462 := !n563
  let n826 := if n97 then n731 else n714
  let n828 := if n97 then n733 else n717
  let n830 := if n97 then n735 else n719
  let n832 := if n97 then n737 else n721
  let n834 := if n97 then n739 else n723
  let n836 := if n97 then n741 else n725
  let n838 := if n97 then n743 else n727
  let n840 := if n97 then n745 else n729
  let n842 := if n97 then n747 else n731
  let n827 := if n97 then n763 else n747
  let n829 := if n97 then n765 else n749
  let n831 := if n97 then n767 else n751
  let n833 := if n97 then n769 else n753
  let n835 := if n97 then n771 else n755
  let n837 := if n97 then n773 else n757
  let n839 := if n97 then n775 else n759
  let n841 := if n97 then n777 else n761
  let n843 := if n97 then n779 else n763
  let n459 := !n646
  let n470 := n645 || n644
  let n546 := n545 || n469
  let n542 := n544 || n474
  let n465 := n468 && n451
  let n475 := !n468
  let n450 := n625 || n626
  let n557 := n640 || n642
  let n693 := n691 || n692
  let n674 := n670 || n671
  let n654 := n651 || n653
  let n707 := n708 && n5
  let n411 := n410 && n83
  let n414 := n527 || n85
  let n416 := n415 && n8
  let n9 := n440 && n91
  let n789 := if n825 then n234 else n695
  let n790 := if n825 then n236 else n696
  let n791 := if n825 then n238 else n643
  let n792 := if n825 then n240 else n403
  let n793 := if n825 then n242 else n697
  let n794 := if n825 then n244 else n698
  let n795 := if n825 then n246 else n647
  let n796 := if n825 then n248 else n648
  let n797 := if n825 then n251 else n655
  let n798 := if n825 then n253 else n678
  let n799 := if n825 then n255 else n680
  let n800 := if n825 then n257 else n681
  let n801 := if n825 then n259 else n683
  let n802 := if n825 then n261 else n684
  let n803 := if n825 then n263 else n686
  let n804 := if n825 then n265 else n687
  let n805 := if n825 then n267 else n689
  let n806 := if n825 then n269 else n690
  let n807 := if n825 then n272 else n657
  let n808 := if n825 then n274 else n658
  let n809 := if n825 then n276 else n660
  let n810 := if n825 then n278 else n661
  let n811 := if n825 then n280 else n663
  let n812 := if n825 then n282 else n664
  let n813 := if n825 then n284 else n666
  let n814 := if n825 then n286 else n667
  let n815 := if n825 then n288 else n672
  let n816 := if n825 then n290 else n844
  let n817 := if n825 then n293 else n845
  let n818 := if n825 then n295 else n846
  let n819 := if n825 then n297 else n847
  let n820 := if n825 then n299 else n848
  let n821 := if n825 then n301 else n849
  let n822 := if n825 then n303 else n850
  let n823 := if n825 then n305 else n851
  let n824 := if n825 then n307 else n852
  let n780 := if n99 then n827 else n826
  let n781 := if n99 then n829 else n828
  let n782 := if n99 then n831 else n830
  let n783 := if n99 then n833 else n832
  let n784 := if n99 then n835 else n834
  let n785 := if n99 then n837 else n836
  let n786 := if n99 then n839 else n838
  let n787 := if n99 then n841 else n840
  let n788 := if n99 then n843 else n842
  let n471 := n469 && n470
  let n630 := n556 || n546
  let n541 := n542 || n543
  let n453 := !n465
  let n476 := n475 && n451
  let n452 := n450 && n451
  let n555 := n557 || n558
  let n675 := n674 || n673
  let n656 := n654 || n655
  let n676 := n654 || n693
  let n82 := n412 && n411
  let n100 := n7 || n416
  let n428 := n6 && n9
  let n700 := !n9
  let n703 := n705 && n9
  let n710 := n711 && n9
  let n19 := if n564 then n789 else n367
  let n20 := if n564 then n790 else n369
  let n21 := if n564 then n791 else false
  let n22 := if n564 then n792 else false
  let n23 := if n564 then n793 else false
  let n24 := if n564 then n794 else false
  let n25 := if n564 then n795 else false
  let n26 := if n564 then n796 else false
  let n27 := if n564 then n797 else false
  let n28 := if n564 then n798 else false
  let n29 := if n564 then n799 else false
  let n30 := if n564 then n800 else false
  let n31 := if n564 then n801 else false
  let n32 := if n564 then n802 else false
  let n33 := if n564 then n803 else false
  let n34 := if n564 then n804 else false
  let n35 := if n564 then n805 else false
  let n36 := if n564 then n806 else false
  let n37 := if n564 then n807 else false
  let n38 := if n564 then n808 else false
  let n39 := if n564 then n809 else false
  let n40 := if n564 then n810 else false
  let n41 := if n564 then n811 else false
  let n42 := if n564 then n812 else false
  let n43 := if n564 then n813 else false
  let n44 := if n564 then n814 else false
  let n45 := if n564 then n815 else false
  let n46 := if n564 then n816 else false
  let n47 := if n564 then n817 else false
  let n48 := if n564 then n818 else false
  let n49 := if n564 then n819 else false
  let n50 := if n564 then n820 else false
  let n51 := if n564 then n821 else false
  let n52 := if n564 then n822 else false
  let n53 := if n564 then n823 else false
  let n54 := if n564 then n824 else false
  let n10 := if n564 then n780 else n348
  let n11 := if n564 then n781 else n350
  let n12 := if n564 then n782 else n353
  let n13 := if n564 then n783 else n355
  let n14 := if n564 then n784 else n357
  let n15 := if n564 then n785 else n359
  let n16 := if n564 then n786 else n361
  let n17 := if n564 then n787 else n363
  let n18 := if n564 then n788 else n365
  let n540 := n541 || n471
  let n455 := n453 && n454
  let n532 := n465 || n452
  let n553 := n555 || n556
  let n463 := !n656
  let n677 := n676 || n675
  let n694 := n676 || n669
  let n958 := if n3 then false else n82
  let n976 := if n3 then true else n100
  let n417 := !n428
  let n529 := n428 || n430
  let n227 := n707 && n700
  let n704 := n703 && n6
  let n80 := n710 && n701
  let n489 := n19 != n389
  let n490 := n20 != n390
  let n491 := n21 != n391
  let n492 := n22 != n392
  let n493 := n23 != n393
  let n494 := n24 != n394
  let n495 := n25 != n395
  let n496 := n26 != n396
  let n497 := n27 != n397
  let n498 := n28 != n398
  let n499 := n29 != n399
  let n500 := n30 != n55
  let n501 := n31 != n56
  let n502 := n32 != n57
  let n503 := n33 != n58
  let n504 := n34 != n59
  let n505 := n35 != n60
  let n506 := n36 != n61
  let n507 := n37 != n62
  let n508 := n38 != n63
  let n509 := n39 != n64
  let n510 := n40 != n65
  let n511 := n41 != n66
  let n512 := n42 != n67
  let n513 := n43 != n68
  let n514 := n44 != n69
  let n515 := n45 != n70
  let n516 := n46 != n71
  let n517 := n47 != n72
  let n518 := n48 != n73
  let n519 := n49 != n74
  let n520 := n50 != n75
  let n521 := n51 != n76
  let n522 := n52 != n77
  let n523 := n53 != n78
  let n524 := n54 != n79
  let n480 := n10 != n308
  let n481 := n11 != n309
  let n482 := n12 != n330
  let n483 := n13 != n351
  let n484 := n14 != n372
  let n485 := n15 != n385
  let n486 := n16 != n386
  let n487 := n17 != n387
  let n488 := n18 != n388
  let n464 := n462 && n463
  let n457 := !n677
  let n460 := !n694
  let n419 := n417 && n418
  let n572 := n489 || n490
  let n573 := n491 || n492
  let n574 := n493 || n494
  let n575 := n495 || n496
  let n576 := n497 || n498
  let n577 := n499 || n500
  let n578 := n501 || n502
  let n579 := n503 || n504
  let n580 := n505 || n506
  let n581 := n507 || n508
  let n582 := n509 || n510
  let n583 := n511 || n512
  let n584 := n513 || n514
  let n585 := n515 || n516
  let n586 := n517 || n518
  let n587 := n519 || n520
  let n588 := n521 || n522
  let n589 := n523 || n524
  let n567 := n291 || n480
  let n568 := n481 || n482
  let n569 := n483 || n484
  let n570 := n485 || n486
  let n571 := n487 || n488
  let n536 := n454 || n464
  let n458 := n456 && n457
  let n461 := n459 && n460
  let n86 := n7 || n419
  let n593 := n572 || n573
  let n594 := n574 || n575
  let n595 := n576 || n577
  let n596 := n578 || n579
  let n597 := n580 || n581
  let n598 := n582 || n583
  let n599 := n584 || n585
  let n600 := n586 || n587
  let n601 := n588 || n589
  let n590 := n566 || n567
  let n591 := n568 || n569
  let n592 := n570 || n571
  let n534 := n536 || n461
  let n962 := if n3 then true else n86
  let n604 := n594 || n595
  let n605 := n596 || n597
  let n606 := n598 || n599
  let n607 := n600 || n601
  let n602 := n590 || n591
  let n603 := n592 || n593
  let n535 := n534 || n458
  let n609 := n604 || n605
  let n610 := n606 || n607
  let n608 := n602 || n603
  let n466 := !n535
  let n611 := n608 || n609
  let n467 := n465 && n466
  let n612 := n611 || n610
  let n537 := n540 || n467
  let n699 := !n612
  let n539 := n537 || n538
  let n706 := n9 && n699
  let n554 := if n476 then n630 else n539
  let n552 := n553 || n554
  let n533 := n552 || n455
  let n448 := n532 || n533
  let n437 := n448 || n102
  let n449 := n87 && n448
  let n426 := !n437
  let n434 := n85 && n437
  let n446 := n449 || n447
  let n427 := n85 && n426
  let n435 := n445 && n446
  let n96 := if n427 then n562 else n853
  let n98 := if n427 then n525 else n854
  let n420 := !n427
  let n528 := n7 || n427
  let n436 := n434 && n435
  let n972 := if n3 then true else n96
  let n974 := if n3 then true else n98
  let n413 := !n528
  let n478 := !n436
  let n84 := n413 && n414
  let n431 := n477 && n478
  let n960 := if n3 then false else n84
  let n406 := if n431 then false else n102
  let n433 := n431 && n432
  let n407 := n405 && n406
  let n423 := !n433
  let n530 := n531 || n433
  let n409 := if n436 then n407 else n407
  let n424 := n423 && n89
  let n90 := n530 || n425
  let n101 := n408 && n409
  let n421 := n529 || n424
  let n966 := if n3 then true else n90
  let n422 := n420 && n421
  let n88 := n7 || n422
  let n964 := if n3 then true else n88
  let ev_p0_goal_hold := if n709 && !n706 then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_retry := if true && n704 then RTL2Lean.Event.hit else .quiet
  let next : State := { regs := if clockEdge then BitVec.ofNat _ (RTL2Lean.pack [n30, n31, n32, n33, n34, n35, n36, n37, n38, n39, n40, n41, n42, n43, n44, n45, n46, n47, n48, n49, n50, n51, n52, n53, n54, n80, n101, n103, n105, n107, n109, n111, n113, n115, n117, n119, n121, n123, n125, n127, n129, n131, n133, n135, n137, n139, n141, n143, n145, n147, n149, n151, n153, n155, n157, n159, n161, n163, n165, n167, n169, n171, n173, n175, n177, n179, n181, n183, n185, n187, n189, n191, n193, n195, n197, n199, n201, n203, n205, n207, n209, n211, n213, n215, n217, n219, n221, n223, n225, n227, n229, n231, n233, n235, n237, n239, n241, n243, n245, n247, false, n250, n252, n254, n256, n258, n260, n262, n264, n266, n268, false, n271, n273, n275, n277, n279, n281, n283, n285, n287, n289, false, n292, n294, n296, n298, n300, n302, n304, n306, n10, n11, n310, n312, n314, n316, n318, n320, n322, n324, n326, n328, n12, n331, n333, n335, n337, n339, n341, n343, n345, n347, n349, n13, n352, n354, n356, n358, n360, n362, n364, n366, n368, n370, n14, n373, n375, n377, n379, n381, n383, n15, n16, n17, n18, n19, n20, n21, n22, n23, n24, n25, n26, n27, n28, n29, n958, n960, n962, n964, n966, n968, n970, n972, n974, n976]) else BitVec.ofNat _ (RTL2Lean.pack [n55, n56, n57, n58, n59, n60, n61, n62, n63, n64, n65, n66, n67, n68, n69, n70, n71, n72, n73, n74, n75, n76, n77, n78, n79, n81, n102, n104, n106, n108, n110, n112, n114, n116, n118, n120, n122, n124, n126, n128, n130, n132, n134, n136, n138, n140, n142, n144, n146, n148, n150, n152, n154, n156, n158, n160, n162, n164, n166, n168, n170, n172, n174, n176, n178, n180, n182, n184, n186, n188, n190, n192, n194, n196, n198, n200, n202, n204, n206, n208, n210, n212, n214, n216, n218, n220, n222, n224, n226, n228, n230, n232, n234, n236, n238, n240, n242, n244, n246, n248, n249, n251, n253, n255, n257, n259, n261, n263, n265, n267, n269, n270, n272, n274, n276, n278, n280, n282, n284, n286, n288, n290, n291, n293, n295, n297, n299, n301, n303, n305, n307, n308, n309, n311, n313, n315, n317, n319, n321, n323, n325, n327, n329, n330, n332, n334, n336, n338, n340, n342, n344, n346, n348, n350, n351, n353, n355, n357, n359, n361, n363, n365, n367, n369, n371, n372, n374, n376, n378, n380, n382, n384, n385, n386, n387, n388, n389, n390, n391, n392, n393, n394, n395, n396, n397, n398, n399, n83, n85, n87, n89, n91, n93, n95, n97, n99, n8]) }
  (next, ⟨{ «io_mem_req_bits_addr» := BitVec.ofNat _ (RTL2Lean.pack [false, false, false, n10, n11, n12, n13, n14, n15, n16, n17, n18, n19, n20, n21, n22, n23, n24, n25, n26, n27, n28, n29, n30, n31, n32, n33, n34, n35, n36, n37, n38, n39, n40, n41, n42, n43, n44, n45, n46, n47, n48, n49, n50, n51, n52, n53, n54]), «io_mem_req_valid» := BitVec.ofNat _ (RTL2Lean.pack [n9]), «io_req_ready» := BitVec.ofNat _ (RTL2Lean.pack [n8]) }, #[ev_p0_goal_hold, ev_p1_goal_retry], #[n709, false]⟩)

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

def p0_goal_hold_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_hold_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_hold_holds f
def p0_goal_hold_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_hold_holds (frameAt s inputs n)

def p1_goal_retry_hit (frame : Frame) : Prop := frame.events[1]! = .hit
def p1_goal_retry_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p1_goal_retry_hit f

end Model
