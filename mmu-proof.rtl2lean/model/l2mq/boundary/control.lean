import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «flush» : BitVec 5
  «payload» : BitVec 43
  «pop» : BitVec 1
  «push» : BitVec 1
  «reset» : BitVec 1
  deriving Repr, Inhabited

structure Outputs where
  «ready» : BitVec 1
  «valid» : BitVec 1
  deriving Repr, Inhabited

structure State where
  regs : BitVec 64

structure Frame where
  outputs : Outputs
  events : Array RTL2Lean.Event
  enabledAssertions : Array Bool
  deriving Repr, Inhabited

def initialState (unconstrained : BitVec 64 := 0) : State :=
  { regs := (unconstrained &&& BitVec.ofNat _ 0xfffbffffffffff80) }

def init (state : State) : Prop :=
  (state.regs &&& BitVec.ofNat _ 0x400000000007f) = BitVec.ofNat _ 0x0

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
private def evaluate (clockEdge : Bool) (state : State) (input : Inputs) : State × Frame :=
  let n4 := input.«flush».getLsbD 0
  let n5 := input.«flush».getLsbD 1
  let n6 := input.«flush».getLsbD 2
  let n7 := input.«flush».getLsbD 3
  let n8 := input.«flush».getLsbD 4
  let n11 := input.«payload».getLsbD 0
  let n12 := input.«payload».getLsbD 1
  let n13 := input.«payload».getLsbD 2
  let n14 := input.«payload».getLsbD 3
  let n15 := input.«payload».getLsbD 4
  let n16 := input.«payload».getLsbD 5
  let n17 := input.«payload».getLsbD 6
  let n18 := input.«payload».getLsbD 7
  let n19 := input.«payload».getLsbD 8
  let n20 := input.«payload».getLsbD 9
  let n21 := input.«payload».getLsbD 10
  let n22 := input.«payload».getLsbD 11
  let n23 := input.«payload».getLsbD 12
  let n24 := input.«payload».getLsbD 13
  let n25 := input.«payload».getLsbD 14
  let n26 := input.«payload».getLsbD 15
  let n27 := input.«payload».getLsbD 16
  let n28 := input.«payload».getLsbD 17
  let n29 := input.«payload».getLsbD 18
  let n30 := input.«payload».getLsbD 19
  let n31 := input.«payload».getLsbD 20
  let n32 := input.«payload».getLsbD 21
  let n33 := input.«payload».getLsbD 22
  let n34 := input.«payload».getLsbD 23
  let n35 := input.«payload».getLsbD 24
  let n36 := input.«payload».getLsbD 25
  let n37 := input.«payload».getLsbD 26
  let n38 := input.«payload».getLsbD 27
  let n39 := input.«payload».getLsbD 28
  let n40 := input.«payload».getLsbD 29
  let n41 := input.«payload».getLsbD 30
  let n42 := input.«payload».getLsbD 31
  let n43 := input.«payload».getLsbD 32
  let n44 := input.«payload».getLsbD 33
  let n45 := input.«payload».getLsbD 34
  let n46 := input.«payload».getLsbD 35
  let n47 := input.«payload».getLsbD 36
  let n48 := input.«payload».getLsbD 37
  let n49 := input.«payload».getLsbD 38
  let n50 := input.«payload».getLsbD 39
  let n51 := input.«payload».getLsbD 40
  let n52 := input.«payload».getLsbD 41
  let n53 := input.«payload».getLsbD 42
  let n10 := input.«pop».getLsbD 0
  let n9 := input.«push».getLsbD 0
  let n3 := input.«reset».getLsbD 0
  let n57 := state.regs.getLsbD 0
  let n59 := state.regs.getLsbD 1
  let n61 := state.regs.getLsbD 2
  let n63 := state.regs.getLsbD 3
  let n65 := state.regs.getLsbD 4
  let n67 := state.regs.getLsbD 5
  let n69 := state.regs.getLsbD 6
  let n70 := state.regs.getLsbD 7
  let n71 := state.regs.getLsbD 8
  let n72 := state.regs.getLsbD 9
  let n73 := state.regs.getLsbD 10
  let n74 := state.regs.getLsbD 11
  let n75 := state.regs.getLsbD 12
  let n76 := state.regs.getLsbD 13
  let n77 := state.regs.getLsbD 14
  let n78 := state.regs.getLsbD 15
  let n79 := state.regs.getLsbD 16
  let n80 := state.regs.getLsbD 17
  let n81 := state.regs.getLsbD 18
  let n82 := state.regs.getLsbD 19
  let n83 := state.regs.getLsbD 20
  let n84 := state.regs.getLsbD 21
  let n85 := state.regs.getLsbD 22
  let n86 := state.regs.getLsbD 23
  let n87 := state.regs.getLsbD 24
  let n88 := state.regs.getLsbD 25
  let n89 := state.regs.getLsbD 26
  let n90 := state.regs.getLsbD 27
  let n91 := state.regs.getLsbD 28
  let n92 := state.regs.getLsbD 29
  let n93 := state.regs.getLsbD 30
  let n94 := state.regs.getLsbD 31
  let n95 := state.regs.getLsbD 32
  let n96 := state.regs.getLsbD 33
  let n97 := state.regs.getLsbD 34
  let n98 := state.regs.getLsbD 35
  let n99 := state.regs.getLsbD 36
  let n100 := state.regs.getLsbD 37
  let n101 := state.regs.getLsbD 38
  let n102 := state.regs.getLsbD 39
  let n103 := state.regs.getLsbD 40
  let n104 := state.regs.getLsbD 41
  let n105 := state.regs.getLsbD 42
  let n106 := state.regs.getLsbD 43
  let n107 := state.regs.getLsbD 44
  let n108 := state.regs.getLsbD 45
  let n109 := state.regs.getLsbD 46
  let n110 := state.regs.getLsbD 47
  let n111 := state.regs.getLsbD 48
  let n112 := state.regs.getLsbD 49
  let n114 := state.regs.getLsbD 50
  let n642 := state.regs.getLsbD 51
  let n644 := state.regs.getLsbD 52
  let n646 := state.regs.getLsbD 53
  let n648 := state.regs.getLsbD 54
  let n650 := state.regs.getLsbD 55
  let n652 := state.regs.getLsbD 56
  let n654 := state.regs.getLsbD 57
  let n656 := state.regs.getLsbD 58
  let n658 := state.regs.getLsbD 59
  let n660 := state.regs.getLsbD 60
  let n662 := state.regs.getLsbD 61
  let n664 := state.regs.getLsbD 62
  let n666 := state.regs.getLsbD 63
  let n116 := if n3 then false else n642
  let n118 := if n3 then false else n644
  let n120 := if n3 then false else n646
  let n122 := if n3 then false else n648
  let n124 := if n3 then false else n650
  let n126 := if n3 then false else n652
  let n128 := if n3 then false else n654
  let n130 := if n3 then false else n656
  let n132 := if n3 then false else n658
  let n134 := if n3 then false else n660
  let n136 := if n3 then false else n662
  let n138 := if n3 then false else n664
  let n140 := if n3 then false else n666
  let n142 := !false
  let n143 := !n69
  let n144 := !n67
  let n145 := !n65
  let n146 := !n59
  let n147 := !n61
  let n148 := !n63
  let n149 := !n57
  let n175 := n59 != n57
  let n184 := n59 && n57
  let n209 := n63 && n61
  let n222 := n67 && n65
  let n257 := n4 || n5
  let n260 := n11 != n70
  let n261 := n12 != n71
  let n262 := n13 != n72
  let n263 := n14 != n73
  let n264 := n15 != n74
  let n265 := n16 != n75
  let n266 := n17 != n76
  let n267 := n18 != n77
  let n268 := n19 != n78
  let n269 := n20 != n79
  let n270 := n21 != n80
  let n271 := n22 != n81
  let n272 := n23 != n82
  let n273 := n24 != n83
  let n274 := n25 != n84
  let n275 := n26 != n85
  let n276 := n27 != n86
  let n277 := n28 != n87
  let n278 := n29 != n88
  let n279 := n30 != n89
  let n280 := n31 != n90
  let n281 := n32 != n91
  let n282 := n33 != n92
  let n283 := n34 != n93
  let n284 := n35 != n94
  let n285 := n36 != n95
  let n286 := n37 != n96
  let n287 := n38 != n97
  let n288 := n39 != n98
  let n289 := n40 != n99
  let n290 := n41 != n100
  let n291 := n42 != n101
  let n292 := n43 != n102
  let n293 := n44 != n103
  let n294 := n45 != n104
  let n295 := n46 != n105
  let n296 := n47 != n106
  let n297 := n48 != n107
  let n298 := n49 != n108
  let n299 := n50 != n109
  let n300 := n51 != n110
  let n301 := n52 != n111
  let n302 := n53 != n112
  let n310 := n61 || n63
  let n330 := n57 || n59
  let n346 := n65 || n67
  let n413 := n6 || n7
  let n417 := !n10
  let n418 := !n9
  let n419 := !n114
  let n420 := !n3
  let n252 := !n116
  let n141 := !n118
  let n155 := !n120
  let n157 := n120 != n118
  let n158 := n120 && n118
  let n154 := !n122
  let n237 := n124 && n122
  let n156 := !n128
  let n152 := !n130
  let n242 := n130 != n118
  let n151 := !n132
  let n166 := n132 != n130
  let n167 := n132 && n130
  let n243 := n132 != n120
  let n150 := !n134
  let n244 := n134 != n122
  let n238 := n136 && n134
  let n245 := n136 != n124
  let n246 := n138 != n126
  let n153 := !n140
  let n247 := n140 != n128
  let n196 := n142 && n69
  let n223 := n142 && n142
  let n219 := n142 && n143
  let n197 := n144 && n65
  let n342 := n65 || n144
  let n220 := n67 && n145
  let n231 := n144 && n145
  let n329 := n145 || n67
  let n213 := n146 && n57
  let n309 := n57 || n146
  let n211 := n63 && n147
  let n328 := n147 || n63
  let n200 := n148 && n147
  let n201 := n148 && n61
  let n334 := n147 || n148
  let n339 := n61 || n148
  let n236 := n57 || n149
  let n338 := n149 || n146
  let n345 := n149 || n59
  let n407 := n149 && n59
  let n176 := n61 && n184
  let n185 := n61 != n184
  let n178 := n209 && n184
  let n256 := n257 || n6
  let n349 := n260 || n261
  let n350 := n262 || n263
  let n351 := n264 || n265
  let n352 := n266 || n267
  let n353 := n268 || n269
  let n354 := n270 || n271
  let n355 := n272 || n273
  let n356 := n274 || n275
  let n357 := n276 || n277
  let n358 := n278 || n279
  let n359 := n280 || n281
  let n360 := n282 || n283
  let n361 := n284 || n285
  let n362 := n286 || n287
  let n363 := n288 || n289
  let n364 := n290 || n291
  let n365 := n292 || n293
  let n366 := n294 || n295
  let n367 := n296 || n297
  let n368 := n298 || n299
  let n369 := n300 || n301
  let n312 := n346 || n69
  let n414 := n257 || n413
  let n430 := n419 || n3
  let n461 := n420 && n9
  let n313 := n141 || n155
  let n159 := n122 != n158
  let n160 := n122 && n158
  let n314 := n154 || n124
  let n162 := n237 && n158
  let n315 := n126 || n156
  let n318 := n152 || n151
  let n168 := n134 != n167
  let n169 := n134 && n167
  let n323 := n242 || n243
  let n319 := n150 || n136
  let n171 := n238 && n167
  let n324 := n244 || n245
  let n320 := n138 || n153
  let n325 := n246 || n247
  let n192 := n196 && n67
  let n191 := n223 && n223
  let n221 := n219 && n222
  let n194 := n196 && n197
  let n233 := n67 || n197
  let n336 := n342 || n69
  let n207 := n219 && n220
  let n229 := n219 && n231
  let n332 := n329 || n143
  let n212 := n59 || n213
  let n402 := n213 && n209
  let n311 := n309 || n310
  let n396 := n213 && n211
  let n331 := n330 || n328
  let n199 := n200 && n184
  let n198 := n63 || n201
  let n335 := n330 || n334
  let n343 := n309 || n339
  let n235 := n59 && n236
  let n340 := n338 || n339
  let n347 := n345 || n310
  let n408 := n407 && n200
  let n177 := n63 != n176
  let n179 := n65 != n178
  let n180 := n65 && n178
  let n182 := n222 && n178
  let n254 := n256 || n7
  let n370 := n349 || n350
  let n371 := n351 || n352
  let n372 := n353 || n354
  let n373 := n355 || n356
  let n374 := n357 || n358
  let n375 := n359 || n360
  let n376 := n361 || n362
  let n377 := n363 || n364
  let n378 := n365 || n366
  let n379 := n367 || n368
  let n380 := n369 || n302
  let n415 := n414 || n8
  let n428 := n430 || n418
  let n161 := n124 != n160
  let n316 := n313 || n314
  let n163 := n126 != n162
  let n164 := n126 && n162
  let n170 := n136 != n169
  let n321 := n318 || n319
  let n172 := n138 != n171
  let n173 := n138 && n171
  let n326 := n323 || n324
  let n189 := n191 && n191
  let n205 := n196 || n221
  let n232 := n219 && n233
  let n210 := n211 && n212
  let n218 := n209 && n212
  let n403 := n402 && n207
  let n258 := n311 || n312
  let n397 := n396 && n207
  let n333 := n331 || n332
  let n391 := n199 && n194
  let n195 := n198 || n199
  let n337 := n335 || n336
  let n344 := n343 || n336
  let n234 := n200 && n235
  let n341 := n340 || n336
  let n348 := n347 || n312
  let n409 := n408 && n229
  let n181 := n67 != n180
  let n183 := n69 != n182
  let n255 := n254 || n8
  let n381 := n370 || n371
  let n382 := n372 || n373
  let n383 := n374 || n375
  let n384 := n376 || n377
  let n385 := n378 || n379
  let n416 := !n415
  let n317 := n316 || n315
  let n165 := n128 != n164
  let n322 := n321 || n320
  let n174 := n140 != n173
  let n327 := n326 || n325
  let n186 := n189 && n189
  let n227 := n196 || n232
  let n208 := n209 || n210
  let n217 := n207 && n218
  let n404 := n403 && n189
  let n398 := n397 && n189
  let n421 := !n333
  let n392 := n391 && n189
  let n193 := n194 && n195
  let n422 := !n337
  let n424 := !n344
  let n230 := n198 || n234
  let n423 := !n341
  let n426 := !n348
  let n410 := n409 && n189
  let n248 := !n255
  let n386 := n381 || n382
  let n387 := n383 || n384
  let n388 := n385 || n380
  let n434 := n420 && n416
  let n500 := if n317 then n141 else false
  let n501 := if n317 then n157 else false
  let n502 := if n317 then n159 else false
  let n503 := if n317 then n161 else false
  let n504 := if n317 then n163 else false
  let n505 := if n317 then n165 else false
  let n506 := if n322 then n152 else false
  let n507 := if n322 then n166 else false
  let n508 := if n322 then n168 else false
  let n509 := if n322 then n170 else false
  let n510 := if n322 then n172 else false
  let n511 := if n322 then n174 else false
  let n250 := !n327
  let n206 := n207 && n208
  let n216 := n205 || n217
  let n304 := n404 && n186
  let n399 := n398 && n186
  let n393 := n392 && n186
  let n190 := n192 || n193
  let n228 := n229 && n230
  let n307 := n410 && n186
  let n389 := n386 || n387
  let n433 := n434 && n421
  let n251 := n250 && n116
  let n253 := n250 && n252
  let n204 := n205 || n206
  let n214 := n189 && n216
  let n187 := n189 && n190
  let n226 := n227 || n228
  let n390 := n389 || n388
  let n54 := !n251
  let n113 := n461 && n251
  let n447 := n423 && n251
  let n451 := n424 && n251
  let n55 := !n253
  let n202 := n189 && n204
  let n215 := n186 && n214
  let n188 := n186 && n187
  let n224 := n189 && n226
  let n427 := !n390
  let n239 := n54 && n9
  let n431 := n433 && n54
  let n443 := n422 && n54
  let n460 := n426 && n54
  let n240 := n10 && n55
  let n259 := n55 != n258
  let n446 := n447 && n55
  let n450 := n451 && n55
  let n203 := n186 && n202
  let n303 := !n215
  let n394 := !n188
  let n225 := n186 && n224
  let n429 := n428 || n427
  let n512 := if n239 then n506 else n130
  let n513 := if n239 then n507 else n132
  let n514 := if n239 then n508 else n134
  let n515 := if n239 then n509 else n136
  let n516 := if n239 then n510 else n138
  let n517 := if n239 then n511 else n140
  let n432 := n431 && n253
  let n442 := n443 && n55
  let n459 := n460 && n253
  let n241 := n239 != n240
  let n518 := if n240 then n500 else n118
  let n519 := if n240 then n501 else n120
  let n520 := if n240 then n502 else n122
  let n521 := if n240 then n503 else n124
  let n522 := if n240 then n504 else n126
  let n523 := if n240 then n505 else n128
  let n425 := !n259
  let n444 := n446 && n9
  let n448 := n450 && n9
  let n400 := !n203
  let n305 := n303 || n304
  let n395 := n394 || n393
  let n306 := !n225
  let n129 := if n255 then false else n512
  let n131 := if n255 then false else n513
  let n133 := if n255 then false else n514
  let n135 := if n255 then false else n515
  let n137 := if n255 then false else n516
  let n139 := if n255 then false else n517
  let n440 := n442 && n9
  let n457 := n459 && n418
  let n249 := if n241 then n239 else n116
  let n117 := if n255 then false else n518
  let n119 := if n255 then false else n519
  let n121 := if n255 then false else n520
  let n123 := if n255 then false else n521
  let n125 := if n255 then false else n522
  let n127 := if n255 then false else n523
  let n445 := n444 && n10
  let n449 := n448 && n417
  let n401 := n400 || n399
  let n405 := !n305
  let n308 := n306 || n307
  let n657 := if n3 then false else n129
  let n659 := if n3 then false else n131
  let n661 := if n3 then false else n133
  let n663 := if n3 then false else n135
  let n665 := if n3 then false else n137
  let n667 := if n3 then false else n139
  let n441 := n440 && n10
  let n458 := n457 && n10
  let n115 := n248 && n249
  let n645 := if n3 then false else n117
  let n647 := if n3 then false else n119
  let n649 := if n3 then false else n121
  let n651 := if n3 then false else n123
  let n653 := if n3 then false else n125
  let n655 := if n3 then false else n127
  let n406 := n405 || n304
  let n411 := !n308
  let n643 := if n3 then false else n115
  let n439 := n406 && n395
  let n412 := n411 || n307
  let n438 := n439 && n54
  let n456 := n412 && n401
  let n437 := n438 && n55
  let n455 := n456 && n54
  let n435 := n437 && n418
  let n454 := n455 && n9
  let n436 := n435 && n10
  let n452 := n454 && n417
  let n493 := if n436 then n149 else false
  let n494 := if n436 then n175 else false
  let n495 := if n436 then n185 else false
  let n496 := if n436 then n177 else false
  let n497 := if n436 then n179 else false
  let n498 := if n436 then n181 else false
  let n499 := if n436 then n183 else false
  let n453 := n452 && n425
  let n486 := if n441 then true else n493
  let n487 := if n441 then false else n494
  let n488 := if n441 then true else n495
  let n489 := if n441 then true else n496
  let n490 := if n441 then false else n497
  let n491 := if n441 then true else n498
  let n492 := if n441 then false else n499
  let n479 := if n445 then false else n486
  let n480 := if n445 then false else n487
  let n481 := if n445 then true else n488
  let n482 := if n445 then true else n489
  let n483 := if n445 then false else n490
  let n484 := if n445 then true else n491
  let n485 := if n445 then false else n492
  let n468 := if n449 then true else n479
  let n470 := if n449 then true else n480
  let n472 := if n449 then false else n481
  let n474 := if n449 then true else n482
  let n476 := if n449 then false else n483
  let n477 := if n449 then true else n484
  let n478 := if n449 then false else n485
  let n469 := if n453 then n149 else n468
  let n471 := if n453 then n175 else n470
  let n473 := if n453 then n185 else n472
  let n475 := if n453 then n177 else n474
  let n462 := if n453 then n179 else n476
  let n464 := if n453 then n181 else n477
  let n466 := if n453 then n183 else n478
  let n531 := if n458 then false else n469
  let n532 := if n458 then true else n471
  let n533 := if n458 then false else n473
  let n534 := if n458 then false else n475
  let n463 := if n458 then false else n462
  let n465 := if n458 then false else n464
  let n467 := if n458 then false else n466
  let n524 := if n415 then false else n531
  let n525 := if n415 then false else n532
  let n526 := if n415 then false else n533
  let n527 := if n415 then false else n534
  let n528 := if n415 then false else n463
  let n529 := if n415 then false else n465
  let n530 := if n415 then false else n467
  let n56 := if n3 then true else n524
  let n58 := if n3 then false else n525
  let n60 := if n3 then false else n526
  let n62 := if n3 then false else n527
  let n64 := if n3 then false else n528
  let n66 := if n3 then false else n529
  let n68 := if n3 then false else n530
  let ev_p0_env_stable := if true && !n429 then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_roundtrip := if true && n432 then RTL2Lean.Event.hit else .quiet
  let next : State := { regs := if clockEdge then BitVec.ofNat _ (RTL2Lean.pack [n56, n58, n60, n62, n64, n66, n68, n11, n12, n13, n14, n15, n16, n17, n18, n19, n20, n21, n22, n23, n24, n25, n26, n27, n28, n29, n30, n31, n32, n33, n34, n35, n36, n37, n38, n39, n40, n41, n42, n43, n44, n45, n46, n47, n48, n49, n50, n51, n52, n53, n113, n643, n645, n647, n649, n651, n653, n655, n657, n659, n661, n663, n665, n667]) else BitVec.ofNat _ (RTL2Lean.pack [n57, n59, n61, n63, n65, n67, n69, n70, n71, n72, n73, n74, n75, n76, n77, n78, n79, n80, n81, n82, n83, n84, n85, n86, n87, n88, n89, n90, n91, n92, n93, n94, n95, n96, n97, n98, n99, n100, n101, n102, n103, n104, n105, n106, n107, n108, n109, n110, n111, n112, n114, n116, n118, n120, n122, n124, n126, n128, n130, n132, n134, n136, n138, n140]) }
  (next, ⟨{ «ready» := BitVec.ofNat _ (RTL2Lean.pack [n54]), «valid» := BitVec.ofNat _ (RTL2Lean.pack [n55]) }, #[ev_p0_env_stable, ev_p1_goal_roundtrip], #[false, false]⟩)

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
  frame.events[0]! != .failed

def admissible (state : State) (inputs : Nat → Inputs) : Prop :=
  init state ∧ (∀ n, assumes (frameAt state inputs n) = true)

def admissibleThrough (state : State) (inputs : Nat → Inputs) (cycle : Nat) : Prop :=
  ∀ n ≤ cycle, assumes (frameAt state inputs n) = true

def p0_env_stable_constraint (frame : Frame) : Prop := frame.events[0]! ≠ .failed

def p1_goal_roundtrip_hit (frame : Frame) : Prop := frame.events[1]! = .hit
def p1_goal_roundtrip_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p1_goal_roundtrip_hit f

end Model
