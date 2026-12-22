import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «io_csr_hgatp_changed» : BitVec 1
  «io_csr_hgatp_mode» : BitVec 4
  «io_csr_priv_virt» : BitVec 1
  «io_csr_priv_virt_changed» : BitVec 1
  «io_csr_satp_changed» : BitVec 1
  «io_csr_vsatp_changed» : BitVec 1
  «io_csr_vsatp_mode» : BitVec 4
  «io_in_bits_vpn» : BitVec 38
  «io_in_valid» : BitVec 1
  «io_out_ready» : BitVec 1
  «io_sfence_valid» : BitVec 1
  «reset» : BitVec 1
  deriving Repr, Inhabited

structure Outputs where
  «io_out_bits_req_info_s2xlate» : BitVec 2
  «io_out_bits_req_info_vpn» : BitVec 38
  «io_out_valid» : BitVec 1
  deriving Repr, Inhabited

structure State where
  regs : BitVec 185

structure Frame where
  outputs : Outputs
  events : Array RTL2Lean.Event
  enabledAssertions : Array Bool
  deriving Repr, Inhabited

def initialState (unconstrained : BitVec 185 := 0) : State :=
  { regs := unconstrained }

def init (state : State) : Prop :=
  True

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
private def evaluate (clockEdge : Bool) (state : State) (input : Inputs) : State × Frame :=
  let n15 := input.«io_csr_hgatp_changed».getLsbD 0
  let n11 := input.«io_csr_hgatp_mode».getLsbD 0
  let n12 := input.«io_csr_hgatp_mode».getLsbD 1
  let n13 := input.«io_csr_hgatp_mode».getLsbD 2
  let n14 := input.«io_csr_hgatp_mode».getLsbD 3
  let n16 := input.«io_csr_priv_virt».getLsbD 0
  let n17 := input.«io_csr_priv_virt_changed».getLsbD 0
  let n5 := input.«io_csr_satp_changed».getLsbD 0
  let n10 := input.«io_csr_vsatp_changed».getLsbD 0
  let n6 := input.«io_csr_vsatp_mode».getLsbD 0
  let n7 := input.«io_csr_vsatp_mode».getLsbD 1
  let n8 := input.«io_csr_vsatp_mode».getLsbD 2
  let n9 := input.«io_csr_vsatp_mode».getLsbD 3
  let n19 := input.«io_in_bits_vpn».getLsbD 0
  let n20 := input.«io_in_bits_vpn».getLsbD 1
  let n21 := input.«io_in_bits_vpn».getLsbD 2
  let n22 := input.«io_in_bits_vpn».getLsbD 3
  let n23 := input.«io_in_bits_vpn».getLsbD 4
  let n24 := input.«io_in_bits_vpn».getLsbD 5
  let n25 := input.«io_in_bits_vpn».getLsbD 6
  let n26 := input.«io_in_bits_vpn».getLsbD 7
  let n27 := input.«io_in_bits_vpn».getLsbD 8
  let n28 := input.«io_in_bits_vpn».getLsbD 9
  let n29 := input.«io_in_bits_vpn».getLsbD 10
  let n30 := input.«io_in_bits_vpn».getLsbD 11
  let n31 := input.«io_in_bits_vpn».getLsbD 12
  let n32 := input.«io_in_bits_vpn».getLsbD 13
  let n33 := input.«io_in_bits_vpn».getLsbD 14
  let n34 := input.«io_in_bits_vpn».getLsbD 15
  let n35 := input.«io_in_bits_vpn».getLsbD 16
  let n36 := input.«io_in_bits_vpn».getLsbD 17
  let n37 := input.«io_in_bits_vpn».getLsbD 18
  let n38 := input.«io_in_bits_vpn».getLsbD 19
  let n39 := input.«io_in_bits_vpn».getLsbD 20
  let n40 := input.«io_in_bits_vpn».getLsbD 21
  let n41 := input.«io_in_bits_vpn».getLsbD 22
  let n42 := input.«io_in_bits_vpn».getLsbD 23
  let n43 := input.«io_in_bits_vpn».getLsbD 24
  let n44 := input.«io_in_bits_vpn».getLsbD 25
  let n45 := input.«io_in_bits_vpn».getLsbD 26
  let n46 := input.«io_in_bits_vpn».getLsbD 27
  let n47 := input.«io_in_bits_vpn».getLsbD 28
  let n48 := input.«io_in_bits_vpn».getLsbD 29
  let n49 := input.«io_in_bits_vpn».getLsbD 30
  let n50 := input.«io_in_bits_vpn».getLsbD 31
  let n51 := input.«io_in_bits_vpn».getLsbD 32
  let n52 := input.«io_in_bits_vpn».getLsbD 33
  let n53 := input.«io_in_bits_vpn».getLsbD 34
  let n54 := input.«io_in_bits_vpn».getLsbD 35
  let n55 := input.«io_in_bits_vpn».getLsbD 36
  let n56 := input.«io_in_bits_vpn».getLsbD 37
  let n18 := input.«io_in_valid».getLsbD 0
  let n57 := input.«io_out_ready».getLsbD 0
  let n4 := input.«io_sfence_valid».getLsbD 0
  let n3 := input.«reset».getLsbD 0
  let n59 := state.regs.getLsbD 0
  let n60 := state.regs.getLsbD 1
  let n61 := state.regs.getLsbD 2
  let n62 := state.regs.getLsbD 3
  let n63 := state.regs.getLsbD 4
  let n64 := state.regs.getLsbD 5
  let n65 := state.regs.getLsbD 6
  let n66 := state.regs.getLsbD 7
  let n67 := state.regs.getLsbD 8
  let n68 := state.regs.getLsbD 9
  let n69 := state.regs.getLsbD 10
  let n70 := state.regs.getLsbD 11
  let n71 := state.regs.getLsbD 12
  let n72 := state.regs.getLsbD 13
  let n73 := state.regs.getLsbD 14
  let n74 := state.regs.getLsbD 15
  let n75 := state.regs.getLsbD 16
  let n76 := state.regs.getLsbD 17
  let n77 := state.regs.getLsbD 18
  let n78 := state.regs.getLsbD 19
  let n79 := state.regs.getLsbD 20
  let n80 := state.regs.getLsbD 21
  let n81 := state.regs.getLsbD 22
  let n82 := state.regs.getLsbD 23
  let n83 := state.regs.getLsbD 24
  let n84 := state.regs.getLsbD 25
  let n85 := state.regs.getLsbD 26
  let n86 := state.regs.getLsbD 27
  let n87 := state.regs.getLsbD 28
  let n88 := state.regs.getLsbD 29
  let n89 := state.regs.getLsbD 30
  let n90 := state.regs.getLsbD 31
  let n91 := state.regs.getLsbD 32
  let n92 := state.regs.getLsbD 33
  let n93 := state.regs.getLsbD 34
  let n94 := state.regs.getLsbD 35
  let n95 := state.regs.getLsbD 36
  let n96 := state.regs.getLsbD 37
  let n138 := state.regs.getLsbD 38
  let n140 := state.regs.getLsbD 39
  let n142 := state.regs.getLsbD 40
  let n144 := state.regs.getLsbD 41
  let n146 := state.regs.getLsbD 42
  let n148 := state.regs.getLsbD 43
  let n150 := state.regs.getLsbD 44
  let n152 := state.regs.getLsbD 45
  let n154 := state.regs.getLsbD 46
  let n156 := state.regs.getLsbD 47
  let n158 := state.regs.getLsbD 48
  let n160 := state.regs.getLsbD 49
  let n162 := state.regs.getLsbD 50
  let n164 := state.regs.getLsbD 51
  let n166 := state.regs.getLsbD 52
  let n168 := state.regs.getLsbD 53
  let n170 := state.regs.getLsbD 54
  let n172 := state.regs.getLsbD 55
  let n174 := state.regs.getLsbD 56
  let n176 := state.regs.getLsbD 57
  let n178 := state.regs.getLsbD 58
  let n180 := state.regs.getLsbD 59
  let n182 := state.regs.getLsbD 60
  let n184 := state.regs.getLsbD 61
  let n186 := state.regs.getLsbD 62
  let n188 := state.regs.getLsbD 63
  let n190 := state.regs.getLsbD 64
  let n192 := state.regs.getLsbD 65
  let n194 := state.regs.getLsbD 66
  let n196 := state.regs.getLsbD 67
  let n198 := state.regs.getLsbD 68
  let n200 := state.regs.getLsbD 69
  let n202 := state.regs.getLsbD 70
  let n204 := state.regs.getLsbD 71
  let n206 := state.regs.getLsbD 72
  let n208 := state.regs.getLsbD 73
  let n210 := state.regs.getLsbD 74
  let n212 := state.regs.getLsbD 75
  let n214 := state.regs.getLsbD 76
  let n216 := state.regs.getLsbD 77
  let n218 := state.regs.getLsbD 78
  let n220 := state.regs.getLsbD 79
  let n222 := state.regs.getLsbD 80
  let n224 := state.regs.getLsbD 81
  let n226 := state.regs.getLsbD 82
  let n228 := state.regs.getLsbD 83
  let n230 := state.regs.getLsbD 84
  let n232 := state.regs.getLsbD 85
  let n234 := state.regs.getLsbD 86
  let n236 := state.regs.getLsbD 87
  let n238 := state.regs.getLsbD 88
  let n240 := state.regs.getLsbD 89
  let n242 := state.regs.getLsbD 90
  let n244 := state.regs.getLsbD 91
  let n246 := state.regs.getLsbD 92
  let n248 := state.regs.getLsbD 93
  let n250 := state.regs.getLsbD 94
  let n252 := state.regs.getLsbD 95
  let n254 := state.regs.getLsbD 96
  let n256 := state.regs.getLsbD 97
  let n258 := state.regs.getLsbD 98
  let n260 := state.regs.getLsbD 99
  let n262 := state.regs.getLsbD 100
  let n264 := state.regs.getLsbD 101
  let n266 := state.regs.getLsbD 102
  let n268 := state.regs.getLsbD 103
  let n270 := state.regs.getLsbD 104
  let n272 := state.regs.getLsbD 105
  let n274 := state.regs.getLsbD 106
  let n276 := state.regs.getLsbD 107
  let n278 := state.regs.getLsbD 108
  let n280 := state.regs.getLsbD 109
  let n282 := state.regs.getLsbD 110
  let n284 := state.regs.getLsbD 111
  let n286 := state.regs.getLsbD 112
  let n288 := state.regs.getLsbD 113
  let n290 := state.regs.getLsbD 114
  let n292 := state.regs.getLsbD 115
  let n294 := state.regs.getLsbD 116
  let n296 := state.regs.getLsbD 117
  let n298 := state.regs.getLsbD 118
  let n300 := state.regs.getLsbD 119
  let n302 := state.regs.getLsbD 120
  let n304 := state.regs.getLsbD 121
  let n306 := state.regs.getLsbD 122
  let n308 := state.regs.getLsbD 123
  let n310 := state.regs.getLsbD 124
  let n312 := state.regs.getLsbD 125
  let n314 := state.regs.getLsbD 126
  let n316 := state.regs.getLsbD 127
  let n318 := state.regs.getLsbD 128
  let n320 := state.regs.getLsbD 129
  let n322 := state.regs.getLsbD 130
  let n324 := state.regs.getLsbD 131
  let n326 := state.regs.getLsbD 132
  let n328 := state.regs.getLsbD 133
  let n330 := state.regs.getLsbD 134
  let n332 := state.regs.getLsbD 135
  let n334 := state.regs.getLsbD 136
  let n336 := state.regs.getLsbD 137
  let n338 := state.regs.getLsbD 138
  let n340 := state.regs.getLsbD 139
  let n342 := state.regs.getLsbD 140
  let n344 := state.regs.getLsbD 141
  let n346 := state.regs.getLsbD 142
  let n348 := state.regs.getLsbD 143
  let n350 := state.regs.getLsbD 144
  let n352 := state.regs.getLsbD 145
  let n354 := state.regs.getLsbD 146
  let n356 := state.regs.getLsbD 147
  let n358 := state.regs.getLsbD 148
  let n360 := state.regs.getLsbD 149
  let n362 := state.regs.getLsbD 150
  let n364 := state.regs.getLsbD 151
  let n366 := state.regs.getLsbD 152
  let n368 := state.regs.getLsbD 153
  let n370 := state.regs.getLsbD 154
  let n372 := state.regs.getLsbD 155
  let n374 := state.regs.getLsbD 156
  let n376 := state.regs.getLsbD 157
  let n378 := state.regs.getLsbD 158
  let n380 := state.regs.getLsbD 159
  let n382 := state.regs.getLsbD 160
  let n384 := state.regs.getLsbD 161
  let n386 := state.regs.getLsbD 162
  let n388 := state.regs.getLsbD 163
  let n390 := state.regs.getLsbD 164
  let n392 := state.regs.getLsbD 165
  let n394 := state.regs.getLsbD 166
  let n396 := state.regs.getLsbD 167
  let n398 := state.regs.getLsbD 168
  let n400 := state.regs.getLsbD 169
  let n402 := state.regs.getLsbD 170
  let n404 := state.regs.getLsbD 171
  let n406 := state.regs.getLsbD 172
  let n408 := state.regs.getLsbD 173
  let n410 := state.regs.getLsbD 174
  let n412 := state.regs.getLsbD 175
  let n414 := state.regs.getLsbD 176
  let n416 := state.regs.getLsbD 177
  let n879 := state.regs.getLsbD 178
  let n881 := state.regs.getLsbD 179
  let n883 := state.regs.getLsbD 180
  let n885 := state.regs.getLsbD 181
  let n887 := state.regs.getLsbD 182
  let n889 := state.regs.getLsbD 183
  let n891 := state.regs.getLsbD 184
  let n58 := if n3 then false else n891
  let n99 := if n18 then false else n59
  let n100 := if n18 then false else n60
  let n101 := if n18 then false else n61
  let n418 := if n3 then false else n879
  let n420 := if n3 then false else n881
  let n422 := if n3 then false else n883
  let n424 := if n3 then false else n885
  let n426 := if n3 then false else n887
  let n428 := if n3 then false else n889
  let n431 := !n22
  let n450 := n23 && n22
  let n452 := n55 && n54
  let n455 := n51 && n50
  let n460 := n47 && n46
  let n461 := n43 && n42
  let n465 := n39 && n38
  let n467 := n35 && n34
  let n469 := n31 && n30
  let n471 := n27 && n26
  let n486 := n53 && n52
  let n487 := n49 && n48
  let n488 := n45 && n44
  let n489 := n41 && n40
  let n490 := n37 && n36
  let n491 := n33 && n32
  let n492 := n29 && n28
  let n493 := n25 && n24
  let n498 := n4 || n5
  let n511 := n23 != n22
  let n705 := n6 || n7
  let n706 := n8 || n9
  let n845 := n11 || n12
  let n846 := n13 || n14
  let n684 := n57 && n58
  let n430 := !n418
  let n432 := !n420
  let n433 := n420 != n418
  let n494 := n420 && n418
  let n847 := n418 || n420
  let n102 := if n18 then n431 else n62
  let n510 := n138 != n431
  let n579 := n208 != n431
  let n614 := n278 != n431
  let n649 := n348 != n431
  let n451 := n24 && n450
  let n513 := n24 != n450
  let n482 := n486 && n455
  let n473 := n487 && n460
  let n483 := n488 && n461
  let n474 := n489 && n465
  let n484 := n490 && n467
  let n475 := n491 && n469
  let n485 := n492 && n471
  let n446 := n493 && n450
  let n497 := n498 || n10
  let n103 := if n18 then n511 else n63
  let n512 := n140 != n511
  let n580 := n210 != n511
  let n615 := n280 != n511
  let n650 := n350 != n511
  let n692 := n705 || n706
  let n688 := n845 || n846
  let n693 := !n684
  let n708 := n430 || n420
  let n707 := n418 || n432
  let n502 := n684 && n494
  let n851 := if n494 then false else n430
  let n852 := if n494 then false else n433
  let n687 := !n847
  let n515 := n25 != n451
  let n104 := if n18 then n513 else n64
  let n514 := n142 != n513
  let n581 := n212 != n513
  let n616 := n282 != n513
  let n651 := n352 != n513
  let n479 := n482 && n473
  let n477 := n483 && n474
  let n481 := n484 && n475
  let n442 := n485 && n446
  let n444 := n471 && n446
  let n447 := n26 && n446
  let n517 := n26 != n446
  let n495 := n497 || n15
  let n709 := n510 || n512
  let n743 := n579 || n580
  let n777 := n614 || n615
  let n811 := n649 || n650
  let n690 := n16 && n692
  let n689 := n16 && n688
  let n500 := n693 && n58
  let n686 := !n708
  let n685 := !n707
  let n137 := if n502 then n62 else n138
  let n139 := if n502 then n63 else n140
  let n141 := if n502 then n64 else n142
  let n143 := if n502 then n65 else n144
  let n145 := if n502 then n66 else n146
  let n147 := if n502 then n67 else n148
  let n149 := if n502 then n68 else n150
  let n151 := if n502 then n69 else n152
  let n153 := if n502 then n70 else n154
  let n155 := if n502 then n71 else n156
  let n157 := if n502 then n72 else n158
  let n159 := if n502 then n73 else n160
  let n161 := if n502 then n74 else n162
  let n163 := if n502 then n75 else n164
  let n165 := if n502 then n76 else n166
  let n167 := if n502 then n77 else n168
  let n169 := if n502 then n78 else n170
  let n171 := if n502 then n79 else n172
  let n173 := if n502 then n80 else n174
  let n175 := if n502 then n81 else n176
  let n177 := if n502 then n82 else n178
  let n179 := if n502 then n83 else n180
  let n181 := if n502 then n84 else n182
  let n183 := if n502 then n85 else n184
  let n185 := if n502 then n86 else n186
  let n187 := if n502 then n87 else n188
  let n189 := if n502 then n88 else n190
  let n191 := if n502 then n89 else n192
  let n193 := if n502 then n90 else n194
  let n195 := if n502 then n91 else n196
  let n197 := if n502 then n92 else n198
  let n199 := if n502 then n93 else n200
  let n201 := if n502 then n94 else n202
  let n203 := if n502 then n95 else n204
  let n205 := if n502 then n96 else n206
  let n503 := n502 || n422
  let n417 := if n684 then n851 else n418
  let n419 := if n684 then n852 else n420
  let n508 := n684 && n687
  let n105 := if n18 then n515 else n65
  let n516 := n144 != n515
  let n582 := n214 != n515
  let n617 := n284 != n515
  let n652 := n354 != n515
  let n478 := n479 && n477
  let n434 := n475 && n442
  let n438 := n469 && n442
  let n443 := n30 && n442
  let n463 := n481 && n442
  let n525 := n30 != n442
  let n445 := n28 && n444
  let n521 := n28 != n444
  let n519 := n27 != n447
  let n106 := if n18 then n517 else n66
  let n518 := n146 != n517
  let n583 := n216 != n517
  let n618 := n286 != n517
  let n653 := n356 != n517
  let n496 := n495 || n17
  let n691 := n690 && n688
  let n853 := if n690 then false else n689
  let n506 := n684 && n686
  let n504 := n684 && n685
  let n880 := if n3 then false else n417
  let n882 := if n3 then false else n419
  let n347 := if n508 then n62 else n348
  let n349 := if n508 then n63 else n350
  let n351 := if n508 then n64 else n352
  let n353 := if n508 then n65 else n354
  let n355 := if n508 then n66 else n356
  let n357 := if n508 then n67 else n358
  let n359 := if n508 then n68 else n360
  let n361 := if n508 then n69 else n362
  let n363 := if n508 then n70 else n364
  let n365 := if n508 then n71 else n366
  let n367 := if n508 then n72 else n368
  let n369 := if n508 then n73 else n370
  let n371 := if n508 then n74 else n372
  let n373 := if n508 then n75 else n374
  let n375 := if n508 then n76 else n376
  let n377 := if n508 then n77 else n378
  let n379 := if n508 then n78 else n380
  let n381 := if n508 then n79 else n382
  let n383 := if n508 then n80 else n384
  let n385 := if n508 then n81 else n386
  let n387 := if n508 then n82 else n388
  let n389 := if n508 then n83 else n390
  let n391 := if n508 then n84 else n392
  let n393 := if n508 then n85 else n394
  let n395 := if n508 then n86 else n396
  let n397 := if n508 then n87 else n398
  let n399 := if n508 then n88 else n400
  let n401 := if n508 then n89 else n402
  let n403 := if n508 then n90 else n404
  let n405 := if n508 then n91 else n406
  let n407 := if n508 then n92 else n408
  let n409 := if n508 then n93 else n410
  let n411 := if n508 then n94 else n412
  let n413 := if n508 then n95 else n414
  let n415 := if n508 then n96 else n416
  let n509 := n508 || n428
  let n710 := n514 || n516
  let n744 := n581 || n582
  let n778 := n616 || n617
  let n812 := n651 || n652
  let n435 := n34 && n434
  let n468 := n467 && n434
  let n533 := n34 != n434
  let n439 := n32 && n438
  let n529 := n32 != n438
  let n527 := n31 != n443
  let n436 := n465 && n463
  let n448 := n477 && n463
  let n453 := n478 && n463
  let n462 := n474 && n463
  let n464 := n38 && n463
  let n541 := n38 != n463
  let n110 := if n18 then n525 else n70
  let n526 := n154 != n525
  let n587 := n224 != n525
  let n622 := n294 != n525
  let n657 := n364 != n525
  let n523 := n29 != n445
  let n108 := if n18 then n521 else n68
  let n522 := n150 != n521
  let n585 := n220 != n521
  let n620 := n290 != n521
  let n655 := n360 != n521
  let n107 := if n18 then n519 else n67
  let n520 := n148 != n519
  let n584 := n218 != n519
  let n619 := n288 != n519
  let n654 := n358 != n519
  let n704 := !n496
  let n97 := if n691 then true else n690
  let n98 := if n691 then true else n853
  let n277 := if n506 then n62 else n278
  let n279 := if n506 then n63 else n280
  let n281 := if n506 then n64 else n282
  let n283 := if n506 then n65 else n284
  let n285 := if n506 then n66 else n286
  let n287 := if n506 then n67 else n288
  let n289 := if n506 then n68 else n290
  let n291 := if n506 then n69 else n292
  let n293 := if n506 then n70 else n294
  let n295 := if n506 then n71 else n296
  let n297 := if n506 then n72 else n298
  let n299 := if n506 then n73 else n300
  let n301 := if n506 then n74 else n302
  let n303 := if n506 then n75 else n304
  let n305 := if n506 then n76 else n306
  let n307 := if n506 then n77 else n308
  let n309 := if n506 then n78 else n310
  let n311 := if n506 then n79 else n312
  let n313 := if n506 then n80 else n314
  let n315 := if n506 then n81 else n316
  let n317 := if n506 then n82 else n318
  let n319 := if n506 then n83 else n320
  let n321 := if n506 then n84 else n322
  let n323 := if n506 then n85 else n324
  let n325 := if n506 then n86 else n326
  let n327 := if n506 then n87 else n328
  let n329 := if n506 then n88 else n330
  let n331 := if n506 then n89 else n332
  let n333 := if n506 then n90 else n334
  let n335 := if n506 then n91 else n336
  let n337 := if n506 then n92 else n338
  let n339 := if n506 then n93 else n340
  let n341 := if n506 then n94 else n342
  let n343 := if n506 then n95 else n344
  let n345 := if n506 then n96 else n346
  let n507 := n506 || n426
  let n207 := if n504 then n62 else n208
  let n209 := if n504 then n63 else n210
  let n211 := if n504 then n64 else n212
  let n213 := if n504 then n65 else n214
  let n215 := if n504 then n66 else n216
  let n217 := if n504 then n67 else n218
  let n219 := if n504 then n68 else n220
  let n221 := if n504 then n69 else n222
  let n223 := if n504 then n70 else n224
  let n225 := if n504 then n71 else n226
  let n227 := if n504 then n72 else n228
  let n229 := if n504 then n73 else n230
  let n231 := if n504 then n74 else n232
  let n233 := if n504 then n75 else n234
  let n235 := if n504 then n76 else n236
  let n237 := if n504 then n77 else n238
  let n239 := if n504 then n78 else n240
  let n241 := if n504 then n79 else n242
  let n243 := if n504 then n80 else n244
  let n245 := if n504 then n81 else n246
  let n247 := if n504 then n82 else n248
  let n249 := if n504 then n83 else n250
  let n251 := if n504 then n84 else n252
  let n253 := if n504 then n85 else n254
  let n255 := if n504 then n86 else n256
  let n257 := if n504 then n87 else n258
  let n259 := if n504 then n88 else n260
  let n261 := if n504 then n89 else n262
  let n263 := if n504 then n90 else n264
  let n265 := if n504 then n91 else n266
  let n267 := if n504 then n92 else n268
  let n269 := if n504 then n93 else n270
  let n271 := if n504 then n94 else n272
  let n273 := if n504 then n95 else n274
  let n275 := if n504 then n96 else n276
  let n505 := n504 || n424
  let n726 := n709 || n710
  let n760 := n743 || n744
  let n794 := n777 || n778
  let n828 := n811 || n812
  let n535 := n35 != n435
  let n480 := n36 && n468
  let n537 := n36 != n468
  let n114 := if n18 then n533 else n74
  let n534 := n162 != n533
  let n591 := n232 != n533
  let n626 := n302 != n533
  let n661 := n372 != n533
  let n531 := n33 != n439
  let n112 := if n18 then n529 else n72
  let n530 := n158 != n529
  let n589 := n228 != n529
  let n624 := n298 != n529
  let n659 := n368 != n529
  let n111 := if n18 then n527 else n71
  let n528 := n156 != n527
  let n588 := n226 != n527
  let n623 := n296 != n527
  let n658 := n366 != n527
  let n437 := n40 && n436
  let n545 := n40 != n436
  let n449 := n46 && n448
  let n456 := n473 && n448
  let n458 := n460 && n448
  let n557 := n46 != n448
  let n454 := n452 && n453
  let n476 := n54 && n453
  let n573 := n54 != n453
  let n440 := n461 && n462
  let n470 := n42 && n462
  let n549 := n42 != n462
  let n543 := n39 != n464
  let n118 := if n18 then n541 else n78
  let n542 := n170 != n541
  let n595 := n240 != n541
  let n630 := n310 != n541
  let n665 := n380 != n541
  let n109 := if n18 then n523 else n69
  let n524 := n152 != n523
  let n586 := n222 != n523
  let n621 := n292 != n523
  let n656 := n362 != n523
  let n711 := n518 || n520
  let n745 := n583 || n584
  let n779 := n618 || n619
  let n813 := n653 || n654
  let n421 := n704 && n503
  let n427 := n704 && n509
  let n702 := n18 && n704
  let n425 := n704 && n507
  let n423 := n704 && n505
  let n115 := if n18 then n535 else n75
  let n536 := n164 != n535
  let n592 := n234 != n535
  let n627 := n304 != n535
  let n662 := n374 != n535
  let n539 := n37 != n480
  let n116 := if n18 then n537 else n76
  let n538 := n166 != n537
  let n593 := n236 != n537
  let n628 := n306 != n537
  let n663 := n376 != n537
  let n113 := if n18 then n531 else n73
  let n532 := n160 != n531
  let n590 := n230 != n531
  let n625 := n300 != n531
  let n660 := n370 != n531
  let n713 := n526 || n528
  let n747 := n587 || n588
  let n781 := n622 || n623
  let n815 := n657 || n658
  let n547 := n41 != n437
  let n120 := if n18 then n545 else n80
  let n546 := n174 != n545
  let n597 := n244 != n545
  let n632 := n314 != n545
  let n667 := n384 != n545
  let n559 := n47 != n449
  let n457 := n455 && n456
  let n466 := n50 && n456
  let n565 := n50 != n456
  let n459 := n48 && n458
  let n561 := n48 != n458
  let n126 := if n18 then n557 else n86
  let n558 := n186 != n557
  let n603 := n256 != n557
  let n638 := n326 != n557
  let n673 := n396 != n557
  let n577 := n56 != n454
  let n575 := n55 != n476
  let n134 := if n18 then n573 else n94
  let n574 := n202 != n573
  let n611 := n272 != n573
  let n646 := n342 != n573
  let n681 := n412 != n573
  let n441 := n44 && n440
  let n553 := n44 != n440
  let n551 := n43 != n470
  let n122 := if n18 then n549 else n82
  let n550 := n178 != n549
  let n599 := n248 != n549
  let n634 := n318 != n549
  let n669 := n388 != n549
  let n119 := if n18 then n543 else n79
  let n544 := n172 != n543
  let n596 := n242 != n543
  let n631 := n312 != n543
  let n666 := n382 != n543
  let n712 := n522 || n524
  let n746 := n585 || n586
  let n780 := n620 || n621
  let n814 := n655 || n656
  let n884 := if n3 then false else n421
  let n890 := if n3 then false else n427
  let n888 := if n3 then false else n425
  let n886 := if n3 then false else n423
  let n715 := n534 || n536
  let n749 := n591 || n592
  let n783 := n626 || n627
  let n817 := n661 || n662
  let n117 := if n18 then n539 else n77
  let n540 := n168 != n539
  let n594 := n238 != n539
  let n629 := n308 != n539
  let n664 := n378 != n539
  let n714 := n530 || n532
  let n748 := n589 || n590
  let n782 := n624 || n625
  let n816 := n659 || n660
  let n121 := if n18 then n547 else n81
  let n548 := n176 != n547
  let n598 := n246 != n547
  let n633 := n316 != n547
  let n668 := n386 != n547
  let n127 := if n18 then n559 else n87
  let n560 := n188 != n559
  let n604 := n258 != n559
  let n639 := n328 != n559
  let n674 := n398 != n559
  let n472 := n52 && n457
  let n569 := n52 != n457
  let n567 := n51 != n466
  let n130 := if n18 then n565 else n90
  let n566 := n194 != n565
  let n607 := n264 != n565
  let n642 := n334 != n565
  let n677 := n404 != n565
  let n563 := n49 != n459
  let n128 := if n18 then n561 else n88
  let n562 := n190 != n561
  let n605 := n260 != n561
  let n640 := n330 != n561
  let n675 := n400 != n561
  let n136 := if n18 then n577 else n96
  let n578 := n206 != n577
  let n613 := n276 != n577
  let n648 := n346 != n577
  let n683 := n416 != n577
  let n135 := if n18 then n575 else n95
  let n576 := n204 != n575
  let n612 := n274 != n575
  let n647 := n344 != n575
  let n682 := n414 != n575
  let n555 := n45 != n441
  let n124 := if n18 then n553 else n84
  let n554 := n182 != n553
  let n601 := n252 != n553
  let n636 := n322 != n553
  let n671 := n392 != n553
  let n123 := if n18 then n551 else n83
  let n552 := n180 != n551
  let n600 := n250 != n551
  let n635 := n320 != n551
  let n670 := n390 != n551
  let n717 := n542 || n544
  let n751 := n595 || n596
  let n785 := n630 || n631
  let n819 := n665 || n666
  let n727 := n711 || n712
  let n761 := n745 || n746
  let n795 := n779 || n780
  let n829 := n813 || n814
  let n716 := n538 || n540
  let n750 := n593 || n594
  let n784 := n628 || n629
  let n818 := n663 || n664
  let n728 := n713 || n714
  let n762 := n747 || n748
  let n796 := n781 || n782
  let n830 := n815 || n816
  let n718 := n546 || n548
  let n752 := n597 || n598
  let n786 := n632 || n633
  let n820 := n667 || n668
  let n721 := n558 || n560
  let n755 := n603 || n604
  let n789 := n638 || n639
  let n823 := n673 || n674
  let n571 := n53 != n472
  let n132 := if n18 then n569 else n92
  let n570 := n198 != n569
  let n609 := n268 != n569
  let n644 := n338 != n569
  let n679 := n408 != n569
  let n131 := if n18 then n567 else n91
  let n568 := n196 != n567
  let n608 := n266 != n567
  let n643 := n336 != n567
  let n678 := n406 != n567
  let n129 := if n18 then n563 else n89
  let n564 := n192 != n563
  let n606 := n262 != n563
  let n641 := n332 != n563
  let n676 := n402 != n563
  let n725 := n574 || n576
  let n759 := n611 || n612
  let n793 := n646 || n647
  let n827 := n681 || n682
  let n125 := if n18 then n555 else n85
  let n556 := n184 != n555
  let n602 := n254 != n555
  let n637 := n324 != n555
  let n672 := n394 != n555
  let n719 := n550 || n552
  let n753 := n599 || n600
  let n787 := n634 || n635
  let n821 := n669 || n670
  let n735 := n726 || n727
  let n769 := n760 || n761
  let n803 := n794 || n795
  let n837 := n828 || n829
  let n729 := n715 || n716
  let n763 := n749 || n750
  let n797 := n783 || n784
  let n831 := n817 || n818
  let n730 := n717 || n718
  let n764 := n751 || n752
  let n798 := n785 || n786
  let n832 := n819 || n820
  let n133 := if n18 then n571 else n93
  let n572 := n200 != n571
  let n610 := n270 != n571
  let n645 := n340 != n571
  let n680 := n410 != n571
  let n723 := n566 || n568
  let n757 := n607 || n608
  let n791 := n642 || n643
  let n825 := n677 || n678
  let n722 := n562 || n564
  let n756 := n605 || n606
  let n790 := n640 || n641
  let n824 := n675 || n676
  let n734 := n725 || n578
  let n768 := n759 || n613
  let n802 := n793 || n648
  let n836 := n827 || n683
  let n720 := n554 || n556
  let n754 := n601 || n602
  let n788 := n636 || n637
  let n822 := n671 || n672
  let n736 := n728 || n729
  let n770 := n762 || n763
  let n804 := n796 || n797
  let n838 := n830 || n831
  let n724 := n570 || n572
  let n758 := n609 || n610
  let n792 := n644 || n645
  let n826 := n679 || n680
  let n732 := n721 || n722
  let n766 := n755 || n756
  let n800 := n789 || n790
  let n834 := n823 || n824
  let n731 := n719 || n720
  let n765 := n753 || n754
  let n799 := n787 || n788
  let n833 := n821 || n822
  let n739 := n735 || n736
  let n773 := n769 || n770
  let n807 := n803 || n804
  let n841 := n837 || n838
  let n733 := n723 || n724
  let n767 := n757 || n758
  let n801 := n791 || n792
  let n835 := n825 || n826
  let n737 := n730 || n731
  let n771 := n764 || n765
  let n805 := n798 || n799
  let n839 := n832 || n833
  let n738 := n732 || n733
  let n772 := n766 || n767
  let n806 := n800 || n801
  let n840 := n834 || n835
  let n740 := n737 || n738
  let n774 := n771 || n772
  let n808 := n805 || n806
  let n842 := n839 || n840
  let n741 := n739 || n740
  let n775 := n773 || n774
  let n809 := n807 || n808
  let n843 := n841 || n842
  let n742 := n741 || n734
  let n776 := n775 || n768
  let n810 := n809 || n802
  let n844 := n843 || n836
  let n694 := !n742
  let n696 := !n776
  let n698 := !n810
  let n700 := !n844
  let n695 := n694 && n422
  let n697 := n696 && n424
  let n699 := n698 && n426
  let n701 := n700 && n428
  let n848 := n695 || n697
  let n849 := n699 || n701
  let n850 := n848 || n849
  let n703 := !n850
  let n499 := n702 && n703
  let n501 := n499 || n500
  let n429 := n704 && n501
  let n892 := if n3 then false else n429
  let next : State := { regs := if clockEdge then BitVec.ofNat _ (RTL2Lean.pack [n99, n100, n101, n102, n103, n104, n105, n106, n107, n108, n109, n110, n111, n112, n113, n114, n115, n116, n117, n118, n119, n120, n121, n122, n123, n124, n125, n126, n127, n128, n129, n130, n131, n132, n133, n134, n135, n136, n137, n139, n141, n143, n145, n147, n149, n151, n153, n155, n157, n159, n161, n163, n165, n167, n169, n171, n173, n175, n177, n179, n181, n183, n185, n187, n189, n191, n193, n195, n197, n199, n201, n203, n205, n207, n209, n211, n213, n215, n217, n219, n221, n223, n225, n227, n229, n231, n233, n235, n237, n239, n241, n243, n245, n247, n249, n251, n253, n255, n257, n259, n261, n263, n265, n267, n269, n271, n273, n275, n277, n279, n281, n283, n285, n287, n289, n291, n293, n295, n297, n299, n301, n303, n305, n307, n309, n311, n313, n315, n317, n319, n321, n323, n325, n327, n329, n331, n333, n335, n337, n339, n341, n343, n345, n347, n349, n351, n353, n355, n357, n359, n361, n363, n365, n367, n369, n371, n373, n375, n377, n379, n381, n383, n385, n387, n389, n391, n393, n395, n397, n399, n401, n403, n405, n407, n409, n411, n413, n415, n880, n882, n884, n886, n888, n890, n892]) else BitVec.ofNat _ (RTL2Lean.pack [n59, n60, n61, n62, n63, n64, n65, n66, n67, n68, n69, n70, n71, n72, n73, n74, n75, n76, n77, n78, n79, n80, n81, n82, n83, n84, n85, n86, n87, n88, n89, n90, n91, n92, n93, n94, n95, n96, n138, n140, n142, n144, n146, n148, n150, n152, n154, n156, n158, n160, n162, n164, n166, n168, n170, n172, n174, n176, n178, n180, n182, n184, n186, n188, n190, n192, n194, n196, n198, n200, n202, n204, n206, n208, n210, n212, n214, n216, n218, n220, n222, n224, n226, n228, n230, n232, n234, n236, n238, n240, n242, n244, n246, n248, n250, n252, n254, n256, n258, n260, n262, n264, n266, n268, n270, n272, n274, n276, n278, n280, n282, n284, n286, n288, n290, n292, n294, n296, n298, n300, n302, n304, n306, n308, n310, n312, n314, n316, n318, n320, n322, n324, n326, n328, n330, n332, n334, n336, n338, n340, n342, n344, n346, n348, n350, n352, n354, n356, n358, n360, n362, n364, n366, n368, n370, n372, n374, n376, n378, n380, n382, n384, n386, n388, n390, n392, n394, n396, n398, n400, n402, n404, n406, n408, n410, n412, n414, n416, n418, n420, n422, n424, n426, n428, n58]) }
  (next, ⟨{ «io_out_bits_req_info_s2xlate» := BitVec.ofNat _ (RTL2Lean.pack [n97, n98]), «io_out_bits_req_info_vpn» := BitVec.ofNat _ (RTL2Lean.pack [n59, n60, n61, n62, n63, n64, n65, n66, n67, n68, n69, n70, n71, n72, n73, n74, n75, n76, n77, n78, n79, n80, n81, n82, n83, n84, n85, n86, n87, n88, n89, n90, n91, n92, n93, n94, n95, n96]), «io_out_valid» := BitVec.ofNat _ (RTL2Lean.pack [n58]) }, #[], #[]⟩)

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
