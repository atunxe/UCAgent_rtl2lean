import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «_ptw_io_perf_0_value» : BitVec 6
  «_ptw_io_perf_10_value» : BitVec 6
  «_ptw_io_perf_11_value» : BitVec 6
  «_ptw_io_perf_12_value» : BitVec 6
  «_ptw_io_perf_13_value» : BitVec 6
  «_ptw_io_perf_14_value» : BitVec 6
  «_ptw_io_perf_15_value» : BitVec 6
  «_ptw_io_perf_16_value» : BitVec 6
  «_ptw_io_perf_17_value» : BitVec 6
  «_ptw_io_perf_18_value» : BitVec 6
  «_ptw_io_perf_1_value» : BitVec 6
  «_ptw_io_perf_2_value» : BitVec 6
  «_ptw_io_perf_3_value» : BitVec 6
  «_ptw_io_perf_4_value» : BitVec 6
  «_ptw_io_perf_5_value» : BitVec 6
  «_ptw_io_perf_6_value» : BitVec 6
  «_ptw_io_perf_7_value» : BitVec 6
  «_ptw_io_perf_8_value» : BitVec 6
  «_ptw_io_perf_9_value» : BitVec 6
  «io_wfi_wfiReq» : BitVec 1
  «waiting_resp_0» : BitVec 1
  «waiting_resp_1» : BitVec 1
  «waiting_resp_10» : BitVec 1
  «waiting_resp_11» : BitVec 1
  «waiting_resp_12» : BitVec 1
  «waiting_resp_13» : BitVec 1
  «waiting_resp_14» : BitVec 1
  «waiting_resp_15» : BitVec 1
  «waiting_resp_2» : BitVec 1
  «waiting_resp_3» : BitVec 1
  «waiting_resp_4» : BitVec 1
  «waiting_resp_5» : BitVec 1
  «waiting_resp_6» : BitVec 1
  «waiting_resp_7» : BitVec 1
  «waiting_resp_8» : BitVec 1
  «waiting_resp_9» : BitVec 1
  deriving Repr, Inhabited

structure Outputs where
  «io_perf_0_value» : BitVec 6
  «io_perf_10_value» : BitVec 6
  «io_perf_11_value» : BitVec 6
  «io_perf_12_value» : BitVec 6
  «io_perf_13_value» : BitVec 6
  «io_perf_14_value» : BitVec 6
  «io_perf_15_value» : BitVec 6
  «io_perf_16_value» : BitVec 6
  «io_perf_17_value» : BitVec 6
  «io_perf_18_value» : BitVec 6
  «io_perf_1_value» : BitVec 6
  «io_perf_2_value» : BitVec 6
  «io_perf_3_value» : BitVec 6
  «io_perf_4_value» : BitVec 6
  «io_perf_5_value» : BitVec 6
  «io_perf_6_value» : BitVec 6
  «io_perf_7_value» : BitVec 6
  «io_perf_8_value» : BitVec 6
  «io_perf_9_value» : BitVec 6
  «io_wfi_wfiSafe» : BitVec 1
  deriving Repr, Inhabited

structure State where
  regs : BitVec 230

structure Frame where
  outputs : Outputs
  events : Array RTL2Lean.Event
  enabledAssertions : Array Bool
  deriving Repr, Inhabited

def initialState (unconstrained : BitVec 230 := 0) : State :=
  { regs := unconstrained }

def init (state : State) : Prop :=
  True

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
def step (state : State) (input : Inputs) : State × Frame :=
  let n21 := input.«_ptw_io_perf_0_value».getLsbD 0
  let n22 := input.«_ptw_io_perf_0_value».getLsbD 1
  let n23 := input.«_ptw_io_perf_0_value».getLsbD 2
  let n24 := input.«_ptw_io_perf_0_value».getLsbD 3
  let n25 := input.«_ptw_io_perf_0_value».getLsbD 4
  let n26 := input.«_ptw_io_perf_0_value».getLsbD 5
  let n81 := input.«_ptw_io_perf_10_value».getLsbD 0
  let n82 := input.«_ptw_io_perf_10_value».getLsbD 1
  let n83 := input.«_ptw_io_perf_10_value».getLsbD 2
  let n84 := input.«_ptw_io_perf_10_value».getLsbD 3
  let n85 := input.«_ptw_io_perf_10_value».getLsbD 4
  let n86 := input.«_ptw_io_perf_10_value».getLsbD 5
  let n87 := input.«_ptw_io_perf_11_value».getLsbD 0
  let n88 := input.«_ptw_io_perf_11_value».getLsbD 1
  let n89 := input.«_ptw_io_perf_11_value».getLsbD 2
  let n90 := input.«_ptw_io_perf_11_value».getLsbD 3
  let n91 := input.«_ptw_io_perf_11_value».getLsbD 4
  let n92 := input.«_ptw_io_perf_11_value».getLsbD 5
  let n93 := input.«_ptw_io_perf_12_value».getLsbD 0
  let n94 := input.«_ptw_io_perf_12_value».getLsbD 1
  let n95 := input.«_ptw_io_perf_12_value».getLsbD 2
  let n96 := input.«_ptw_io_perf_12_value».getLsbD 3
  let n97 := input.«_ptw_io_perf_12_value».getLsbD 4
  let n98 := input.«_ptw_io_perf_12_value».getLsbD 5
  let n99 := input.«_ptw_io_perf_13_value».getLsbD 0
  let n100 := input.«_ptw_io_perf_13_value».getLsbD 1
  let n101 := input.«_ptw_io_perf_13_value».getLsbD 2
  let n102 := input.«_ptw_io_perf_13_value».getLsbD 3
  let n103 := input.«_ptw_io_perf_13_value».getLsbD 4
  let n104 := input.«_ptw_io_perf_13_value».getLsbD 5
  let n105 := input.«_ptw_io_perf_14_value».getLsbD 0
  let n106 := input.«_ptw_io_perf_14_value».getLsbD 1
  let n107 := input.«_ptw_io_perf_14_value».getLsbD 2
  let n108 := input.«_ptw_io_perf_14_value».getLsbD 3
  let n109 := input.«_ptw_io_perf_14_value».getLsbD 4
  let n110 := input.«_ptw_io_perf_14_value».getLsbD 5
  let n111 := input.«_ptw_io_perf_15_value».getLsbD 0
  let n112 := input.«_ptw_io_perf_15_value».getLsbD 1
  let n113 := input.«_ptw_io_perf_15_value».getLsbD 2
  let n114 := input.«_ptw_io_perf_15_value».getLsbD 3
  let n115 := input.«_ptw_io_perf_15_value».getLsbD 4
  let n116 := input.«_ptw_io_perf_15_value».getLsbD 5
  let n117 := input.«_ptw_io_perf_16_value».getLsbD 0
  let n118 := input.«_ptw_io_perf_16_value».getLsbD 1
  let n119 := input.«_ptw_io_perf_16_value».getLsbD 2
  let n120 := input.«_ptw_io_perf_16_value».getLsbD 3
  let n121 := input.«_ptw_io_perf_16_value».getLsbD 4
  let n122 := input.«_ptw_io_perf_16_value».getLsbD 5
  let n123 := input.«_ptw_io_perf_17_value».getLsbD 0
  let n124 := input.«_ptw_io_perf_17_value».getLsbD 1
  let n125 := input.«_ptw_io_perf_17_value».getLsbD 2
  let n126 := input.«_ptw_io_perf_17_value».getLsbD 3
  let n127 := input.«_ptw_io_perf_17_value».getLsbD 4
  let n128 := input.«_ptw_io_perf_17_value».getLsbD 5
  let n129 := input.«_ptw_io_perf_18_value».getLsbD 0
  let n130 := input.«_ptw_io_perf_18_value».getLsbD 1
  let n131 := input.«_ptw_io_perf_18_value».getLsbD 2
  let n132 := input.«_ptw_io_perf_18_value».getLsbD 3
  let n133 := input.«_ptw_io_perf_18_value».getLsbD 4
  let n134 := input.«_ptw_io_perf_18_value».getLsbD 5
  let n27 := input.«_ptw_io_perf_1_value».getLsbD 0
  let n28 := input.«_ptw_io_perf_1_value».getLsbD 1
  let n29 := input.«_ptw_io_perf_1_value».getLsbD 2
  let n30 := input.«_ptw_io_perf_1_value».getLsbD 3
  let n31 := input.«_ptw_io_perf_1_value».getLsbD 4
  let n32 := input.«_ptw_io_perf_1_value».getLsbD 5
  let n33 := input.«_ptw_io_perf_2_value».getLsbD 0
  let n34 := input.«_ptw_io_perf_2_value».getLsbD 1
  let n35 := input.«_ptw_io_perf_2_value».getLsbD 2
  let n36 := input.«_ptw_io_perf_2_value».getLsbD 3
  let n37 := input.«_ptw_io_perf_2_value».getLsbD 4
  let n38 := input.«_ptw_io_perf_2_value».getLsbD 5
  let n39 := input.«_ptw_io_perf_3_value».getLsbD 0
  let n40 := input.«_ptw_io_perf_3_value».getLsbD 1
  let n41 := input.«_ptw_io_perf_3_value».getLsbD 2
  let n42 := input.«_ptw_io_perf_3_value».getLsbD 3
  let n43 := input.«_ptw_io_perf_3_value».getLsbD 4
  let n44 := input.«_ptw_io_perf_3_value».getLsbD 5
  let n45 := input.«_ptw_io_perf_4_value».getLsbD 0
  let n46 := input.«_ptw_io_perf_4_value».getLsbD 1
  let n47 := input.«_ptw_io_perf_4_value».getLsbD 2
  let n48 := input.«_ptw_io_perf_4_value».getLsbD 3
  let n49 := input.«_ptw_io_perf_4_value».getLsbD 4
  let n50 := input.«_ptw_io_perf_4_value».getLsbD 5
  let n51 := input.«_ptw_io_perf_5_value».getLsbD 0
  let n52 := input.«_ptw_io_perf_5_value».getLsbD 1
  let n53 := input.«_ptw_io_perf_5_value».getLsbD 2
  let n54 := input.«_ptw_io_perf_5_value».getLsbD 3
  let n55 := input.«_ptw_io_perf_5_value».getLsbD 4
  let n56 := input.«_ptw_io_perf_5_value».getLsbD 5
  let n57 := input.«_ptw_io_perf_6_value».getLsbD 0
  let n58 := input.«_ptw_io_perf_6_value».getLsbD 1
  let n59 := input.«_ptw_io_perf_6_value».getLsbD 2
  let n60 := input.«_ptw_io_perf_6_value».getLsbD 3
  let n61 := input.«_ptw_io_perf_6_value».getLsbD 4
  let n62 := input.«_ptw_io_perf_6_value».getLsbD 5
  let n63 := input.«_ptw_io_perf_7_value».getLsbD 0
  let n64 := input.«_ptw_io_perf_7_value».getLsbD 1
  let n65 := input.«_ptw_io_perf_7_value».getLsbD 2
  let n66 := input.«_ptw_io_perf_7_value».getLsbD 3
  let n67 := input.«_ptw_io_perf_7_value».getLsbD 4
  let n68 := input.«_ptw_io_perf_7_value».getLsbD 5
  let n69 := input.«_ptw_io_perf_8_value».getLsbD 0
  let n70 := input.«_ptw_io_perf_8_value».getLsbD 1
  let n71 := input.«_ptw_io_perf_8_value».getLsbD 2
  let n72 := input.«_ptw_io_perf_8_value».getLsbD 3
  let n73 := input.«_ptw_io_perf_8_value».getLsbD 4
  let n74 := input.«_ptw_io_perf_8_value».getLsbD 5
  let n75 := input.«_ptw_io_perf_9_value».getLsbD 0
  let n76 := input.«_ptw_io_perf_9_value».getLsbD 1
  let n77 := input.«_ptw_io_perf_9_value».getLsbD 2
  let n78 := input.«_ptw_io_perf_9_value».getLsbD 3
  let n79 := input.«_ptw_io_perf_9_value».getLsbD 4
  let n80 := input.«_ptw_io_perf_9_value».getLsbD 5
  let n3 := input.«io_wfi_wfiReq».getLsbD 0
  let n4 := input.«waiting_resp_0».getLsbD 0
  let n5 := input.«waiting_resp_1».getLsbD 0
  let n14 := input.«waiting_resp_10».getLsbD 0
  let n15 := input.«waiting_resp_11».getLsbD 0
  let n16 := input.«waiting_resp_12».getLsbD 0
  let n17 := input.«waiting_resp_13».getLsbD 0
  let n18 := input.«waiting_resp_14».getLsbD 0
  let n19 := input.«waiting_resp_15».getLsbD 0
  let n6 := input.«waiting_resp_2».getLsbD 0
  let n7 := input.«waiting_resp_3».getLsbD 0
  let n8 := input.«waiting_resp_4».getLsbD 0
  let n9 := input.«waiting_resp_5».getLsbD 0
  let n10 := input.«waiting_resp_6».getLsbD 0
  let n11 := input.«waiting_resp_7».getLsbD 0
  let n12 := input.«waiting_resp_8».getLsbD 0
  let n13 := input.«waiting_resp_9».getLsbD 0
  let n20 := state.regs.getLsbD 0
  let n135 := state.regs.getLsbD 1
  let n136 := state.regs.getLsbD 2
  let n137 := state.regs.getLsbD 3
  let n138 := state.regs.getLsbD 4
  let n139 := state.regs.getLsbD 5
  let n140 := state.regs.getLsbD 6
  let n141 := state.regs.getLsbD 7
  let n142 := state.regs.getLsbD 8
  let n143 := state.regs.getLsbD 9
  let n144 := state.regs.getLsbD 10
  let n145 := state.regs.getLsbD 11
  let n146 := state.regs.getLsbD 12
  let n147 := state.regs.getLsbD 13
  let n148 := state.regs.getLsbD 14
  let n149 := state.regs.getLsbD 15
  let n150 := state.regs.getLsbD 16
  let n151 := state.regs.getLsbD 17
  let n152 := state.regs.getLsbD 18
  let n153 := state.regs.getLsbD 19
  let n154 := state.regs.getLsbD 20
  let n155 := state.regs.getLsbD 21
  let n156 := state.regs.getLsbD 22
  let n157 := state.regs.getLsbD 23
  let n158 := state.regs.getLsbD 24
  let n159 := state.regs.getLsbD 25
  let n160 := state.regs.getLsbD 26
  let n161 := state.regs.getLsbD 27
  let n162 := state.regs.getLsbD 28
  let n163 := state.regs.getLsbD 29
  let n164 := state.regs.getLsbD 30
  let n165 := state.regs.getLsbD 31
  let n166 := state.regs.getLsbD 32
  let n167 := state.regs.getLsbD 33
  let n168 := state.regs.getLsbD 34
  let n169 := state.regs.getLsbD 35
  let n170 := state.regs.getLsbD 36
  let n171 := state.regs.getLsbD 37
  let n172 := state.regs.getLsbD 38
  let n173 := state.regs.getLsbD 39
  let n174 := state.regs.getLsbD 40
  let n175 := state.regs.getLsbD 41
  let n176 := state.regs.getLsbD 42
  let n177 := state.regs.getLsbD 43
  let n178 := state.regs.getLsbD 44
  let n179 := state.regs.getLsbD 45
  let n180 := state.regs.getLsbD 46
  let n181 := state.regs.getLsbD 47
  let n182 := state.regs.getLsbD 48
  let n183 := state.regs.getLsbD 49
  let n184 := state.regs.getLsbD 50
  let n185 := state.regs.getLsbD 51
  let n186 := state.regs.getLsbD 52
  let n187 := state.regs.getLsbD 53
  let n188 := state.regs.getLsbD 54
  let n189 := state.regs.getLsbD 55
  let n190 := state.regs.getLsbD 56
  let n191 := state.regs.getLsbD 57
  let n192 := state.regs.getLsbD 58
  let n193 := state.regs.getLsbD 59
  let n194 := state.regs.getLsbD 60
  let n195 := state.regs.getLsbD 61
  let n196 := state.regs.getLsbD 62
  let n197 := state.regs.getLsbD 63
  let n198 := state.regs.getLsbD 64
  let n199 := state.regs.getLsbD 65
  let n200 := state.regs.getLsbD 66
  let n201 := state.regs.getLsbD 67
  let n202 := state.regs.getLsbD 68
  let n203 := state.regs.getLsbD 69
  let n204 := state.regs.getLsbD 70
  let n205 := state.regs.getLsbD 71
  let n206 := state.regs.getLsbD 72
  let n207 := state.regs.getLsbD 73
  let n208 := state.regs.getLsbD 74
  let n209 := state.regs.getLsbD 75
  let n210 := state.regs.getLsbD 76
  let n211 := state.regs.getLsbD 77
  let n212 := state.regs.getLsbD 78
  let n213 := state.regs.getLsbD 79
  let n214 := state.regs.getLsbD 80
  let n215 := state.regs.getLsbD 81
  let n216 := state.regs.getLsbD 82
  let n217 := state.regs.getLsbD 83
  let n218 := state.regs.getLsbD 84
  let n219 := state.regs.getLsbD 85
  let n220 := state.regs.getLsbD 86
  let n221 := state.regs.getLsbD 87
  let n222 := state.regs.getLsbD 88
  let n223 := state.regs.getLsbD 89
  let n224 := state.regs.getLsbD 90
  let n225 := state.regs.getLsbD 91
  let n226 := state.regs.getLsbD 92
  let n227 := state.regs.getLsbD 93
  let n228 := state.regs.getLsbD 94
  let n229 := state.regs.getLsbD 95
  let n230 := state.regs.getLsbD 96
  let n231 := state.regs.getLsbD 97
  let n232 := state.regs.getLsbD 98
  let n233 := state.regs.getLsbD 99
  let n234 := state.regs.getLsbD 100
  let n235 := state.regs.getLsbD 101
  let n236 := state.regs.getLsbD 102
  let n237 := state.regs.getLsbD 103
  let n238 := state.regs.getLsbD 104
  let n239 := state.regs.getLsbD 105
  let n240 := state.regs.getLsbD 106
  let n241 := state.regs.getLsbD 107
  let n242 := state.regs.getLsbD 108
  let n243 := state.regs.getLsbD 109
  let n244 := state.regs.getLsbD 110
  let n245 := state.regs.getLsbD 111
  let n246 := state.regs.getLsbD 112
  let n247 := state.regs.getLsbD 113
  let n248 := state.regs.getLsbD 114
  let n249 := state.regs.getLsbD 115
  let n250 := state.regs.getLsbD 116
  let n251 := state.regs.getLsbD 117
  let n252 := state.regs.getLsbD 118
  let n253 := state.regs.getLsbD 119
  let n254 := state.regs.getLsbD 120
  let n255 := state.regs.getLsbD 121
  let n256 := state.regs.getLsbD 122
  let n257 := state.regs.getLsbD 123
  let n258 := state.regs.getLsbD 124
  let n259 := state.regs.getLsbD 125
  let n260 := state.regs.getLsbD 126
  let n261 := state.regs.getLsbD 127
  let n262 := state.regs.getLsbD 128
  let n263 := state.regs.getLsbD 129
  let n264 := state.regs.getLsbD 130
  let n265 := state.regs.getLsbD 131
  let n266 := state.regs.getLsbD 132
  let n267 := state.regs.getLsbD 133
  let n268 := state.regs.getLsbD 134
  let n269 := state.regs.getLsbD 135
  let n270 := state.regs.getLsbD 136
  let n271 := state.regs.getLsbD 137
  let n272 := state.regs.getLsbD 138
  let n273 := state.regs.getLsbD 139
  let n274 := state.regs.getLsbD 140
  let n275 := state.regs.getLsbD 141
  let n276 := state.regs.getLsbD 142
  let n277 := state.regs.getLsbD 143
  let n278 := state.regs.getLsbD 144
  let n279 := state.regs.getLsbD 145
  let n280 := state.regs.getLsbD 146
  let n281 := state.regs.getLsbD 147
  let n282 := state.regs.getLsbD 148
  let n283 := state.regs.getLsbD 149
  let n284 := state.regs.getLsbD 150
  let n285 := state.regs.getLsbD 151
  let n286 := state.regs.getLsbD 152
  let n287 := state.regs.getLsbD 153
  let n288 := state.regs.getLsbD 154
  let n289 := state.regs.getLsbD 155
  let n290 := state.regs.getLsbD 156
  let n291 := state.regs.getLsbD 157
  let n292 := state.regs.getLsbD 158
  let n293 := state.regs.getLsbD 159
  let n294 := state.regs.getLsbD 160
  let n295 := state.regs.getLsbD 161
  let n296 := state.regs.getLsbD 162
  let n297 := state.regs.getLsbD 163
  let n298 := state.regs.getLsbD 164
  let n299 := state.regs.getLsbD 165
  let n300 := state.regs.getLsbD 166
  let n301 := state.regs.getLsbD 167
  let n302 := state.regs.getLsbD 168
  let n303 := state.regs.getLsbD 169
  let n304 := state.regs.getLsbD 170
  let n305 := state.regs.getLsbD 171
  let n306 := state.regs.getLsbD 172
  let n307 := state.regs.getLsbD 173
  let n308 := state.regs.getLsbD 174
  let n309 := state.regs.getLsbD 175
  let n310 := state.regs.getLsbD 176
  let n311 := state.regs.getLsbD 177
  let n312 := state.regs.getLsbD 178
  let n313 := state.regs.getLsbD 179
  let n314 := state.regs.getLsbD 180
  let n315 := state.regs.getLsbD 181
  let n316 := state.regs.getLsbD 182
  let n317 := state.regs.getLsbD 183
  let n318 := state.regs.getLsbD 184
  let n319 := state.regs.getLsbD 185
  let n320 := state.regs.getLsbD 186
  let n321 := state.regs.getLsbD 187
  let n322 := state.regs.getLsbD 188
  let n323 := state.regs.getLsbD 189
  let n324 := state.regs.getLsbD 190
  let n325 := state.regs.getLsbD 191
  let n326 := state.regs.getLsbD 192
  let n327 := state.regs.getLsbD 193
  let n328 := state.regs.getLsbD 194
  let n329 := state.regs.getLsbD 195
  let n330 := state.regs.getLsbD 196
  let n331 := state.regs.getLsbD 197
  let n332 := state.regs.getLsbD 198
  let n333 := state.regs.getLsbD 199
  let n334 := state.regs.getLsbD 200
  let n335 := state.regs.getLsbD 201
  let n336 := state.regs.getLsbD 202
  let n337 := state.regs.getLsbD 203
  let n338 := state.regs.getLsbD 204
  let n339 := state.regs.getLsbD 205
  let n340 := state.regs.getLsbD 206
  let n341 := state.regs.getLsbD 207
  let n342 := state.regs.getLsbD 208
  let n343 := state.regs.getLsbD 209
  let n344 := state.regs.getLsbD 210
  let n345 := state.regs.getLsbD 211
  let n346 := state.regs.getLsbD 212
  let n347 := state.regs.getLsbD 213
  let n348 := state.regs.getLsbD 214
  let n349 := state.regs.getLsbD 215
  let n350 := state.regs.getLsbD 216
  let n351 := state.regs.getLsbD 217
  let n353 := state.regs.getLsbD 218
  let n354 := state.regs.getLsbD 219
  let n355 := state.regs.getLsbD 220
  let n356 := state.regs.getLsbD 221
  let n357 := state.regs.getLsbD 222
  let n358 := state.regs.getLsbD 223
  let n359 := state.regs.getLsbD 224
  let n360 := state.regs.getLsbD 225
  let n361 := state.regs.getLsbD 226
  let n362 := state.regs.getLsbD 227
  let n363 := state.regs.getLsbD 228
  let n364 := state.regs.getLsbD 229
  let n372 := n4 || n5
  let n371 := n372 || n6
  let n370 := n371 || n7
  let n369 := n370 || n8
  let n368 := n369 || n9
  let n367 := n368 || n10
  let n365 := n367 || n11
  let n366 := n365 || n12
  let n379 := n366 || n13
  let n378 := n379 || n14
  let n377 := n378 || n15
  let n376 := n377 || n16
  let n375 := n376 || n17
  let n373 := n375 || n18
  let n374 := n373 || n19
  let n380 := !n374
  let n352 := n351 && n380
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack [n352, n345, n346, n347, n348, n349, n350, n339, n340, n341, n342, n343, n344, n333, n334, n335, n336, n337, n338, n327, n328, n329, n330, n331, n332, n321, n322, n323, n324, n325, n326, n315, n316, n317, n318, n319, n320, n309, n310, n311, n312, n313, n314, n303, n304, n305, n306, n307, n308, n297, n298, n299, n300, n301, n302, n291, n292, n293, n294, n295, n296, n285, n286, n287, n288, n289, n290, n279, n280, n281, n282, n283, n284, n273, n274, n275, n276, n277, n278, n267, n268, n269, n270, n271, n272, n261, n262, n263, n264, n265, n266, n255, n256, n257, n258, n259, n260, n254, n249, n250, n251, n252, n253, n359, n360, n361, n362, n363, n364, n353, n354, n355, n356, n357, n358, n118, n119, n120, n121, n122, n117, n111, n112, n113, n114, n115, n116, n105, n106, n107, n108, n109, n110, n99, n100, n101, n102, n103, n104, n93, n94, n95, n96, n97, n98, n87, n88, n89, n90, n91, n92, n81, n82, n83, n84, n85, n86, n75, n76, n77, n78, n79, n80, n69, n70, n71, n72, n73, n74, n63, n64, n65, n66, n67, n68, n57, n58, n59, n60, n61, n62, n51, n52, n53, n54, n55, n56, n45, n46, n47, n48, n49, n50, n39, n40, n41, n42, n43, n44, n33, n34, n35, n36, n37, n38, n27, n28, n29, n30, n31, n32, n21, n22, n23, n24, n25, n26, n3, n129, n130, n131, n132, n133, n134, n123, n124, n125, n126, n127, n128]) }
  (next, ⟨{ «io_perf_0_value» := BitVec.ofNat _ (RTL2Lean.pack [n135, n136, n137, n138, n139, n140]), «io_perf_10_value» := BitVec.ofNat _ (RTL2Lean.pack [n195, n196, n197, n198, n199, n200]), «io_perf_11_value» := BitVec.ofNat _ (RTL2Lean.pack [n201, n202, n203, n204, n205, n206]), «io_perf_12_value» := BitVec.ofNat _ (RTL2Lean.pack [n207, n208, n209, n210, n211, n212]), «io_perf_13_value» := BitVec.ofNat _ (RTL2Lean.pack [n213, n214, n215, n216, n217, n218]), «io_perf_14_value» := BitVec.ofNat _ (RTL2Lean.pack [n219, n220, n221, n222, n223, n224]), «io_perf_15_value» := BitVec.ofNat _ (RTL2Lean.pack [n225, n226, n227, n228, n229, n230]), «io_perf_16_value» := BitVec.ofNat _ (RTL2Lean.pack [n231, n232, n233, n234, n235, n236]), «io_perf_17_value» := BitVec.ofNat _ (RTL2Lean.pack [n237, n238, n239, n240, n241, n242]), «io_perf_18_value» := BitVec.ofNat _ (RTL2Lean.pack [n243, n244, n245, n246, n247, n248]), «io_perf_1_value» := BitVec.ofNat _ (RTL2Lean.pack [n141, n142, n143, n144, n145, n146]), «io_perf_2_value» := BitVec.ofNat _ (RTL2Lean.pack [n147, n148, n149, n150, n151, n152]), «io_perf_3_value» := BitVec.ofNat _ (RTL2Lean.pack [n153, n154, n155, n156, n157, n158]), «io_perf_4_value» := BitVec.ofNat _ (RTL2Lean.pack [n159, n160, n161, n162, n163, n164]), «io_perf_5_value» := BitVec.ofNat _ (RTL2Lean.pack [n165, n166, n167, n168, n169, n170]), «io_perf_6_value» := BitVec.ofNat _ (RTL2Lean.pack [n171, n172, n173, n174, n175, n176]), «io_perf_7_value» := BitVec.ofNat _ (RTL2Lean.pack [n177, n178, n179, n180, n181, n182]), «io_perf_8_value» := BitVec.ofNat _ (RTL2Lean.pack [n183, n184, n185, n186, n187, n188]), «io_perf_9_value» := BitVec.ofNat _ (RTL2Lean.pack [n189, n190, n191, n192, n193, n194]), «io_wfi_wfiSafe» := BitVec.ofNat _ (RTL2Lean.pack [n20]) }, #[], #[]⟩)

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
