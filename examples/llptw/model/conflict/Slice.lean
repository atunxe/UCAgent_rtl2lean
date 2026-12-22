import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «_bitmap_arb_io_out_valid» : BitVec 1
  «entries_0_req_info_s2xlate» : BitVec 2
  «entries_0_req_info_source» : BitVec 2
  «entries_0_req_info_vpn» : BitVec 38
  «entries_1_req_info_s2xlate» : BitVec 2
  «entries_1_req_info_source» : BitVec 2
  «entries_1_req_info_vpn» : BitVec 38
  «entries_2_req_info_s2xlate» : BitVec 2
  «entries_2_req_info_source» : BitVec 2
  «entries_2_req_info_vpn» : BitVec 38
  «entries_3_req_info_s2xlate» : BitVec 2
  «entries_3_req_info_source» : BitVec 2
  «entries_3_req_info_vpn» : BitVec 38
  «entries_4_req_info_s2xlate» : BitVec 2
  «entries_4_req_info_source» : BitVec 2
  «entries_4_req_info_vpn» : BitVec 38
  «entries_5_req_info_s2xlate» : BitVec 2
  «entries_5_req_info_source» : BitVec 2
  «entries_5_req_info_vpn» : BitVec 38
  «io_csr_hgatp_changed» : BitVec 1
  «io_csr_mbmc_BME» : BitVec 1
  «io_csr_mbmc_CMODE» : BitVec 1
  «io_csr_priv_virt_changed» : BitVec 1
  «io_csr_satp_changed» : BitVec 1
  «io_csr_vsatp_changed» : BitVec 1
  «io_sfence_valid» : BitVec 1
  «prev_id» : BitVec 4
  «prev_vpn» : BitVec 38
  «stalled_cache» : BitVec 1
  «stalled_out» : BitVec 1
  «state_0» : BitVec 4
  «state_1» : BitVec 4
  «state_2» : BitVec 4
  «state_3» : BitVec 4
  «state_4» : BitVec 4
  «state_5» : BitVec 4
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
  let n33 := input.«_bitmap_arb_io_out_valid».getLsbD 0
  let n116 := input.«entries_0_req_info_s2xlate».getLsbD 0
  let n117 := input.«entries_0_req_info_s2xlate».getLsbD 1
  let n118 := input.«entries_0_req_info_source».getLsbD 0
  let n119 := input.«entries_0_req_info_source».getLsbD 1
  let n78 := input.«entries_0_req_info_vpn».getLsbD 0
  let n79 := input.«entries_0_req_info_vpn».getLsbD 1
  let n80 := input.«entries_0_req_info_vpn».getLsbD 2
  let n81 := input.«entries_0_req_info_vpn».getLsbD 3
  let n82 := input.«entries_0_req_info_vpn».getLsbD 4
  let n83 := input.«entries_0_req_info_vpn».getLsbD 5
  let n84 := input.«entries_0_req_info_vpn».getLsbD 6
  let n85 := input.«entries_0_req_info_vpn».getLsbD 7
  let n86 := input.«entries_0_req_info_vpn».getLsbD 8
  let n87 := input.«entries_0_req_info_vpn».getLsbD 9
  let n88 := input.«entries_0_req_info_vpn».getLsbD 10
  let n89 := input.«entries_0_req_info_vpn».getLsbD 11
  let n90 := input.«entries_0_req_info_vpn».getLsbD 12
  let n91 := input.«entries_0_req_info_vpn».getLsbD 13
  let n92 := input.«entries_0_req_info_vpn».getLsbD 14
  let n93 := input.«entries_0_req_info_vpn».getLsbD 15
  let n94 := input.«entries_0_req_info_vpn».getLsbD 16
  let n95 := input.«entries_0_req_info_vpn».getLsbD 17
  let n96 := input.«entries_0_req_info_vpn».getLsbD 18
  let n97 := input.«entries_0_req_info_vpn».getLsbD 19
  let n98 := input.«entries_0_req_info_vpn».getLsbD 20
  let n99 := input.«entries_0_req_info_vpn».getLsbD 21
  let n100 := input.«entries_0_req_info_vpn».getLsbD 22
  let n101 := input.«entries_0_req_info_vpn».getLsbD 23
  let n102 := input.«entries_0_req_info_vpn».getLsbD 24
  let n103 := input.«entries_0_req_info_vpn».getLsbD 25
  let n104 := input.«entries_0_req_info_vpn».getLsbD 26
  let n105 := input.«entries_0_req_info_vpn».getLsbD 27
  let n106 := input.«entries_0_req_info_vpn».getLsbD 28
  let n107 := input.«entries_0_req_info_vpn».getLsbD 29
  let n108 := input.«entries_0_req_info_vpn».getLsbD 30
  let n109 := input.«entries_0_req_info_vpn».getLsbD 31
  let n110 := input.«entries_0_req_info_vpn».getLsbD 32
  let n111 := input.«entries_0_req_info_vpn».getLsbD 33
  let n112 := input.«entries_0_req_info_vpn».getLsbD 34
  let n113 := input.«entries_0_req_info_vpn».getLsbD 35
  let n114 := input.«entries_0_req_info_vpn».getLsbD 36
  let n115 := input.«entries_0_req_info_vpn».getLsbD 37
  let n158 := input.«entries_1_req_info_s2xlate».getLsbD 0
  let n159 := input.«entries_1_req_info_s2xlate».getLsbD 1
  let n160 := input.«entries_1_req_info_source».getLsbD 0
  let n161 := input.«entries_1_req_info_source».getLsbD 1
  let n120 := input.«entries_1_req_info_vpn».getLsbD 0
  let n121 := input.«entries_1_req_info_vpn».getLsbD 1
  let n122 := input.«entries_1_req_info_vpn».getLsbD 2
  let n123 := input.«entries_1_req_info_vpn».getLsbD 3
  let n124 := input.«entries_1_req_info_vpn».getLsbD 4
  let n125 := input.«entries_1_req_info_vpn».getLsbD 5
  let n126 := input.«entries_1_req_info_vpn».getLsbD 6
  let n127 := input.«entries_1_req_info_vpn».getLsbD 7
  let n128 := input.«entries_1_req_info_vpn».getLsbD 8
  let n129 := input.«entries_1_req_info_vpn».getLsbD 9
  let n130 := input.«entries_1_req_info_vpn».getLsbD 10
  let n131 := input.«entries_1_req_info_vpn».getLsbD 11
  let n132 := input.«entries_1_req_info_vpn».getLsbD 12
  let n133 := input.«entries_1_req_info_vpn».getLsbD 13
  let n134 := input.«entries_1_req_info_vpn».getLsbD 14
  let n135 := input.«entries_1_req_info_vpn».getLsbD 15
  let n136 := input.«entries_1_req_info_vpn».getLsbD 16
  let n137 := input.«entries_1_req_info_vpn».getLsbD 17
  let n138 := input.«entries_1_req_info_vpn».getLsbD 18
  let n139 := input.«entries_1_req_info_vpn».getLsbD 19
  let n140 := input.«entries_1_req_info_vpn».getLsbD 20
  let n141 := input.«entries_1_req_info_vpn».getLsbD 21
  let n142 := input.«entries_1_req_info_vpn».getLsbD 22
  let n143 := input.«entries_1_req_info_vpn».getLsbD 23
  let n144 := input.«entries_1_req_info_vpn».getLsbD 24
  let n145 := input.«entries_1_req_info_vpn».getLsbD 25
  let n146 := input.«entries_1_req_info_vpn».getLsbD 26
  let n147 := input.«entries_1_req_info_vpn».getLsbD 27
  let n148 := input.«entries_1_req_info_vpn».getLsbD 28
  let n149 := input.«entries_1_req_info_vpn».getLsbD 29
  let n150 := input.«entries_1_req_info_vpn».getLsbD 30
  let n151 := input.«entries_1_req_info_vpn».getLsbD 31
  let n152 := input.«entries_1_req_info_vpn».getLsbD 32
  let n153 := input.«entries_1_req_info_vpn».getLsbD 33
  let n154 := input.«entries_1_req_info_vpn».getLsbD 34
  let n155 := input.«entries_1_req_info_vpn».getLsbD 35
  let n156 := input.«entries_1_req_info_vpn».getLsbD 36
  let n157 := input.«entries_1_req_info_vpn».getLsbD 37
  let n200 := input.«entries_2_req_info_s2xlate».getLsbD 0
  let n201 := input.«entries_2_req_info_s2xlate».getLsbD 1
  let n202 := input.«entries_2_req_info_source».getLsbD 0
  let n203 := input.«entries_2_req_info_source».getLsbD 1
  let n162 := input.«entries_2_req_info_vpn».getLsbD 0
  let n163 := input.«entries_2_req_info_vpn».getLsbD 1
  let n164 := input.«entries_2_req_info_vpn».getLsbD 2
  let n165 := input.«entries_2_req_info_vpn».getLsbD 3
  let n166 := input.«entries_2_req_info_vpn».getLsbD 4
  let n167 := input.«entries_2_req_info_vpn».getLsbD 5
  let n168 := input.«entries_2_req_info_vpn».getLsbD 6
  let n169 := input.«entries_2_req_info_vpn».getLsbD 7
  let n170 := input.«entries_2_req_info_vpn».getLsbD 8
  let n171 := input.«entries_2_req_info_vpn».getLsbD 9
  let n172 := input.«entries_2_req_info_vpn».getLsbD 10
  let n173 := input.«entries_2_req_info_vpn».getLsbD 11
  let n174 := input.«entries_2_req_info_vpn».getLsbD 12
  let n175 := input.«entries_2_req_info_vpn».getLsbD 13
  let n176 := input.«entries_2_req_info_vpn».getLsbD 14
  let n177 := input.«entries_2_req_info_vpn».getLsbD 15
  let n178 := input.«entries_2_req_info_vpn».getLsbD 16
  let n179 := input.«entries_2_req_info_vpn».getLsbD 17
  let n180 := input.«entries_2_req_info_vpn».getLsbD 18
  let n181 := input.«entries_2_req_info_vpn».getLsbD 19
  let n182 := input.«entries_2_req_info_vpn».getLsbD 20
  let n183 := input.«entries_2_req_info_vpn».getLsbD 21
  let n184 := input.«entries_2_req_info_vpn».getLsbD 22
  let n185 := input.«entries_2_req_info_vpn».getLsbD 23
  let n186 := input.«entries_2_req_info_vpn».getLsbD 24
  let n187 := input.«entries_2_req_info_vpn».getLsbD 25
  let n188 := input.«entries_2_req_info_vpn».getLsbD 26
  let n189 := input.«entries_2_req_info_vpn».getLsbD 27
  let n190 := input.«entries_2_req_info_vpn».getLsbD 28
  let n191 := input.«entries_2_req_info_vpn».getLsbD 29
  let n192 := input.«entries_2_req_info_vpn».getLsbD 30
  let n193 := input.«entries_2_req_info_vpn».getLsbD 31
  let n194 := input.«entries_2_req_info_vpn».getLsbD 32
  let n195 := input.«entries_2_req_info_vpn».getLsbD 33
  let n196 := input.«entries_2_req_info_vpn».getLsbD 34
  let n197 := input.«entries_2_req_info_vpn».getLsbD 35
  let n198 := input.«entries_2_req_info_vpn».getLsbD 36
  let n199 := input.«entries_2_req_info_vpn».getLsbD 37
  let n242 := input.«entries_3_req_info_s2xlate».getLsbD 0
  let n243 := input.«entries_3_req_info_s2xlate».getLsbD 1
  let n244 := input.«entries_3_req_info_source».getLsbD 0
  let n245 := input.«entries_3_req_info_source».getLsbD 1
  let n204 := input.«entries_3_req_info_vpn».getLsbD 0
  let n205 := input.«entries_3_req_info_vpn».getLsbD 1
  let n206 := input.«entries_3_req_info_vpn».getLsbD 2
  let n207 := input.«entries_3_req_info_vpn».getLsbD 3
  let n208 := input.«entries_3_req_info_vpn».getLsbD 4
  let n209 := input.«entries_3_req_info_vpn».getLsbD 5
  let n210 := input.«entries_3_req_info_vpn».getLsbD 6
  let n211 := input.«entries_3_req_info_vpn».getLsbD 7
  let n212 := input.«entries_3_req_info_vpn».getLsbD 8
  let n213 := input.«entries_3_req_info_vpn».getLsbD 9
  let n214 := input.«entries_3_req_info_vpn».getLsbD 10
  let n215 := input.«entries_3_req_info_vpn».getLsbD 11
  let n216 := input.«entries_3_req_info_vpn».getLsbD 12
  let n217 := input.«entries_3_req_info_vpn».getLsbD 13
  let n218 := input.«entries_3_req_info_vpn».getLsbD 14
  let n219 := input.«entries_3_req_info_vpn».getLsbD 15
  let n220 := input.«entries_3_req_info_vpn».getLsbD 16
  let n221 := input.«entries_3_req_info_vpn».getLsbD 17
  let n222 := input.«entries_3_req_info_vpn».getLsbD 18
  let n223 := input.«entries_3_req_info_vpn».getLsbD 19
  let n224 := input.«entries_3_req_info_vpn».getLsbD 20
  let n225 := input.«entries_3_req_info_vpn».getLsbD 21
  let n226 := input.«entries_3_req_info_vpn».getLsbD 22
  let n227 := input.«entries_3_req_info_vpn».getLsbD 23
  let n228 := input.«entries_3_req_info_vpn».getLsbD 24
  let n229 := input.«entries_3_req_info_vpn».getLsbD 25
  let n230 := input.«entries_3_req_info_vpn».getLsbD 26
  let n231 := input.«entries_3_req_info_vpn».getLsbD 27
  let n232 := input.«entries_3_req_info_vpn».getLsbD 28
  let n233 := input.«entries_3_req_info_vpn».getLsbD 29
  let n234 := input.«entries_3_req_info_vpn».getLsbD 30
  let n235 := input.«entries_3_req_info_vpn».getLsbD 31
  let n236 := input.«entries_3_req_info_vpn».getLsbD 32
  let n237 := input.«entries_3_req_info_vpn».getLsbD 33
  let n238 := input.«entries_3_req_info_vpn».getLsbD 34
  let n239 := input.«entries_3_req_info_vpn».getLsbD 35
  let n240 := input.«entries_3_req_info_vpn».getLsbD 36
  let n241 := input.«entries_3_req_info_vpn».getLsbD 37
  let n284 := input.«entries_4_req_info_s2xlate».getLsbD 0
  let n285 := input.«entries_4_req_info_s2xlate».getLsbD 1
  let n286 := input.«entries_4_req_info_source».getLsbD 0
  let n287 := input.«entries_4_req_info_source».getLsbD 1
  let n246 := input.«entries_4_req_info_vpn».getLsbD 0
  let n247 := input.«entries_4_req_info_vpn».getLsbD 1
  let n248 := input.«entries_4_req_info_vpn».getLsbD 2
  let n249 := input.«entries_4_req_info_vpn».getLsbD 3
  let n250 := input.«entries_4_req_info_vpn».getLsbD 4
  let n251 := input.«entries_4_req_info_vpn».getLsbD 5
  let n252 := input.«entries_4_req_info_vpn».getLsbD 6
  let n253 := input.«entries_4_req_info_vpn».getLsbD 7
  let n254 := input.«entries_4_req_info_vpn».getLsbD 8
  let n255 := input.«entries_4_req_info_vpn».getLsbD 9
  let n256 := input.«entries_4_req_info_vpn».getLsbD 10
  let n257 := input.«entries_4_req_info_vpn».getLsbD 11
  let n258 := input.«entries_4_req_info_vpn».getLsbD 12
  let n259 := input.«entries_4_req_info_vpn».getLsbD 13
  let n260 := input.«entries_4_req_info_vpn».getLsbD 14
  let n261 := input.«entries_4_req_info_vpn».getLsbD 15
  let n262 := input.«entries_4_req_info_vpn».getLsbD 16
  let n263 := input.«entries_4_req_info_vpn».getLsbD 17
  let n264 := input.«entries_4_req_info_vpn».getLsbD 18
  let n265 := input.«entries_4_req_info_vpn».getLsbD 19
  let n266 := input.«entries_4_req_info_vpn».getLsbD 20
  let n267 := input.«entries_4_req_info_vpn».getLsbD 21
  let n268 := input.«entries_4_req_info_vpn».getLsbD 22
  let n269 := input.«entries_4_req_info_vpn».getLsbD 23
  let n270 := input.«entries_4_req_info_vpn».getLsbD 24
  let n271 := input.«entries_4_req_info_vpn».getLsbD 25
  let n272 := input.«entries_4_req_info_vpn».getLsbD 26
  let n273 := input.«entries_4_req_info_vpn».getLsbD 27
  let n274 := input.«entries_4_req_info_vpn».getLsbD 28
  let n275 := input.«entries_4_req_info_vpn».getLsbD 29
  let n276 := input.«entries_4_req_info_vpn».getLsbD 30
  let n277 := input.«entries_4_req_info_vpn».getLsbD 31
  let n278 := input.«entries_4_req_info_vpn».getLsbD 32
  let n279 := input.«entries_4_req_info_vpn».getLsbD 33
  let n280 := input.«entries_4_req_info_vpn».getLsbD 34
  let n281 := input.«entries_4_req_info_vpn».getLsbD 35
  let n282 := input.«entries_4_req_info_vpn».getLsbD 36
  let n283 := input.«entries_4_req_info_vpn».getLsbD 37
  let n326 := input.«entries_5_req_info_s2xlate».getLsbD 0
  let n327 := input.«entries_5_req_info_s2xlate».getLsbD 1
  let n328 := input.«entries_5_req_info_source».getLsbD 0
  let n329 := input.«entries_5_req_info_source».getLsbD 1
  let n288 := input.«entries_5_req_info_vpn».getLsbD 0
  let n289 := input.«entries_5_req_info_vpn».getLsbD 1
  let n290 := input.«entries_5_req_info_vpn».getLsbD 2
  let n291 := input.«entries_5_req_info_vpn».getLsbD 3
  let n292 := input.«entries_5_req_info_vpn».getLsbD 4
  let n293 := input.«entries_5_req_info_vpn».getLsbD 5
  let n294 := input.«entries_5_req_info_vpn».getLsbD 6
  let n295 := input.«entries_5_req_info_vpn».getLsbD 7
  let n296 := input.«entries_5_req_info_vpn».getLsbD 8
  let n297 := input.«entries_5_req_info_vpn».getLsbD 9
  let n298 := input.«entries_5_req_info_vpn».getLsbD 10
  let n299 := input.«entries_5_req_info_vpn».getLsbD 11
  let n300 := input.«entries_5_req_info_vpn».getLsbD 12
  let n301 := input.«entries_5_req_info_vpn».getLsbD 13
  let n302 := input.«entries_5_req_info_vpn».getLsbD 14
  let n303 := input.«entries_5_req_info_vpn».getLsbD 15
  let n304 := input.«entries_5_req_info_vpn».getLsbD 16
  let n305 := input.«entries_5_req_info_vpn».getLsbD 17
  let n306 := input.«entries_5_req_info_vpn».getLsbD 18
  let n307 := input.«entries_5_req_info_vpn».getLsbD 19
  let n308 := input.«entries_5_req_info_vpn».getLsbD 20
  let n309 := input.«entries_5_req_info_vpn».getLsbD 21
  let n310 := input.«entries_5_req_info_vpn».getLsbD 22
  let n311 := input.«entries_5_req_info_vpn».getLsbD 23
  let n312 := input.«entries_5_req_info_vpn».getLsbD 24
  let n313 := input.«entries_5_req_info_vpn».getLsbD 25
  let n314 := input.«entries_5_req_info_vpn».getLsbD 26
  let n315 := input.«entries_5_req_info_vpn».getLsbD 27
  let n316 := input.«entries_5_req_info_vpn».getLsbD 28
  let n317 := input.«entries_5_req_info_vpn».getLsbD 29
  let n318 := input.«entries_5_req_info_vpn».getLsbD 30
  let n319 := input.«entries_5_req_info_vpn».getLsbD 31
  let n320 := input.«entries_5_req_info_vpn».getLsbD 32
  let n321 := input.«entries_5_req_info_vpn».getLsbD 33
  let n322 := input.«entries_5_req_info_vpn».getLsbD 34
  let n323 := input.«entries_5_req_info_vpn».getLsbD 35
  let n324 := input.«entries_5_req_info_vpn».getLsbD 36
  let n325 := input.«entries_5_req_info_vpn».getLsbD 37
  let n29 := input.«io_csr_hgatp_changed».getLsbD 0
  let n31 := input.«io_csr_mbmc_BME».getLsbD 0
  let n32 := input.«io_csr_mbmc_CMODE».getLsbD 0
  let n30 := input.«io_csr_priv_virt_changed».getLsbD 0
  let n27 := input.«io_csr_satp_changed».getLsbD 0
  let n28 := input.«io_csr_vsatp_changed».getLsbD 0
  let n26 := input.«io_sfence_valid».getLsbD 0
  let n36 := input.«prev_id».getLsbD 0
  let n37 := input.«prev_id».getLsbD 1
  let n38 := input.«prev_id».getLsbD 2
  let n39 := input.«prev_id».getLsbD 3
  let n40 := input.«prev_vpn».getLsbD 0
  let n41 := input.«prev_vpn».getLsbD 1
  let n42 := input.«prev_vpn».getLsbD 2
  let n43 := input.«prev_vpn».getLsbD 3
  let n44 := input.«prev_vpn».getLsbD 4
  let n45 := input.«prev_vpn».getLsbD 5
  let n46 := input.«prev_vpn».getLsbD 6
  let n47 := input.«prev_vpn».getLsbD 7
  let n48 := input.«prev_vpn».getLsbD 8
  let n49 := input.«prev_vpn».getLsbD 9
  let n50 := input.«prev_vpn».getLsbD 10
  let n51 := input.«prev_vpn».getLsbD 11
  let n52 := input.«prev_vpn».getLsbD 12
  let n53 := input.«prev_vpn».getLsbD 13
  let n54 := input.«prev_vpn».getLsbD 14
  let n55 := input.«prev_vpn».getLsbD 15
  let n56 := input.«prev_vpn».getLsbD 16
  let n57 := input.«prev_vpn».getLsbD 17
  let n58 := input.«prev_vpn».getLsbD 18
  let n59 := input.«prev_vpn».getLsbD 19
  let n60 := input.«prev_vpn».getLsbD 20
  let n61 := input.«prev_vpn».getLsbD 21
  let n62 := input.«prev_vpn».getLsbD 22
  let n63 := input.«prev_vpn».getLsbD 23
  let n64 := input.«prev_vpn».getLsbD 24
  let n65 := input.«prev_vpn».getLsbD 25
  let n66 := input.«prev_vpn».getLsbD 26
  let n67 := input.«prev_vpn».getLsbD 27
  let n68 := input.«prev_vpn».getLsbD 28
  let n69 := input.«prev_vpn».getLsbD 29
  let n70 := input.«prev_vpn».getLsbD 30
  let n71 := input.«prev_vpn».getLsbD 31
  let n72 := input.«prev_vpn».getLsbD 32
  let n73 := input.«prev_vpn».getLsbD 33
  let n74 := input.«prev_vpn».getLsbD 34
  let n75 := input.«prev_vpn».getLsbD 35
  let n76 := input.«prev_vpn».getLsbD 36
  let n77 := input.«prev_vpn».getLsbD 37
  let n35 := input.«stalled_cache».getLsbD 0
  let n34 := input.«stalled_out».getLsbD 0
  let n2 := input.«state_0».getLsbD 0
  let n3 := input.«state_0».getLsbD 1
  let n4 := input.«state_0».getLsbD 2
  let n5 := input.«state_0».getLsbD 3
  let n6 := input.«state_1».getLsbD 0
  let n7 := input.«state_1».getLsbD 1
  let n8 := input.«state_1».getLsbD 2
  let n9 := input.«state_1».getLsbD 3
  let n10 := input.«state_2».getLsbD 0
  let n11 := input.«state_2».getLsbD 1
  let n12 := input.«state_2».getLsbD 2
  let n13 := input.«state_2».getLsbD 3
  let n14 := input.«state_3».getLsbD 0
  let n15 := input.«state_3».getLsbD 1
  let n16 := input.«state_3».getLsbD 2
  let n17 := input.«state_3».getLsbD 3
  let n18 := input.«state_4».getLsbD 0
  let n19 := input.«state_4».getLsbD 1
  let n20 := input.«state_4».getLsbD 2
  let n21 := input.«state_4».getLsbD 3
  let n22 := input.«state_5».getLsbD 0
  let n23 := input.«state_5».getLsbD 1
  let n24 := input.«state_5».getLsbD 2
  let n25 := input.«state_5».getLsbD 3
  let n330 := !n20
  let n331 := !n19
  let n332 := !n24
  let n333 := !n23
  let n334 := !n5
  let n335 := !n2
  let n336 := !n9
  let n337 := !n6
  let n338 := !n13
  let n339 := !n10
  let n340 := !n17
  let n341 := !n14
  let n342 := !n21
  let n343 := !n18
  let n344 := !n25
  let n345 := !n22
  let n346 := !n4
  let n347 := !n3
  let n348 := !n8
  let n349 := !n7
  let n350 := !n12
  let n351 := !n11
  let n352 := !n16
  let n353 := !n15
  let n357 := n26 || n27
  let n833 := !n32
  let n925 := !n35
  let n926 := !n34
  let n920 := n330 || n21
  let n919 := n18 || n331
  let n917 := n332 || n25
  let n916 := n22 || n333
  let n914 := n4 || n334
  let n913 := n335 || n3
  let n911 := n8 || n336
  let n910 := n337 || n7
  let n908 := n12 || n338
  let n907 := n339 || n11
  let n905 := n16 || n340
  let n904 := n341 || n15
  let n902 := n20 || n342
  let n901 := n343 || n19
  let n899 := n24 || n344
  let n898 := n345 || n23
  let n856 := n346 || n5
  let n855 := n2 || n347
  let n853 := n348 || n9
  let n852 := n6 || n349
  let n850 := n350 || n13
  let n849 := n10 || n351
  let n847 := n352 || n17
  let n846 := n14 || n353
  let n356 := n357 || n28
  let n834 := n31 && n833
  let n921 := n919 || n920
  let n918 := n916 || n917
  let n915 := n913 || n914
  let n912 := n910 || n911
  let n909 := n907 || n908
  let n906 := n904 || n905
  let n903 := n901 || n902
  let n900 := n898 || n899
  let n857 := n855 || n856
  let n854 := n852 || n853
  let n851 := n849 || n850
  let n848 := n846 || n847
  let n354 := n356 || n29
  let n780 := !n921
  let n777 := !n918
  let n700 := if n915 then false else n78
  let n702 := if n915 then false else n79
  let n704 := if n915 then false else n80
  let n706 := if n915 then false else n81
  let n708 := if n915 then false else n82
  let n710 := if n915 then false else n83
  let n712 := if n915 then false else n84
  let n714 := if n915 then false else n85
  let n716 := if n915 then false else n86
  let n718 := if n915 then false else n87
  let n720 := if n915 then false else n88
  let n722 := if n915 then false else n89
  let n724 := if n915 then false else n90
  let n726 := if n915 then false else n91
  let n728 := if n915 then false else n92
  let n730 := if n915 then false else n93
  let n732 := if n915 then false else n94
  let n734 := if n915 then false else n95
  let n736 := if n915 then false else n96
  let n738 := if n915 then false else n97
  let n740 := if n915 then false else n98
  let n742 := if n915 then false else n99
  let n744 := if n915 then false else n100
  let n746 := if n915 then false else n101
  let n748 := if n915 then false else n102
  let n750 := if n915 then false else n103
  let n752 := if n915 then false else n104
  let n754 := if n915 then false else n105
  let n756 := if n915 then false else n106
  let n758 := if n915 then false else n107
  let n760 := if n915 then false else n108
  let n762 := if n915 then false else n109
  let n764 := if n915 then false else n110
  let n766 := if n915 then false else n111
  let n768 := if n915 then false else n112
  let n770 := if n915 then false else n113
  let n772 := if n915 then false else n114
  let n774 := if n915 then false else n115
  let n842 := !n915
  let n701 := if n912 then false else n120
  let n703 := if n912 then false else n121
  let n705 := if n912 then false else n122
  let n707 := if n912 then false else n123
  let n709 := if n912 then false else n124
  let n711 := if n912 then false else n125
  let n713 := if n912 then false else n126
  let n715 := if n912 then false else n127
  let n717 := if n912 then false else n128
  let n719 := if n912 then false else n129
  let n721 := if n912 then false else n130
  let n723 := if n912 then false else n131
  let n725 := if n912 then false else n132
  let n727 := if n912 then false else n133
  let n729 := if n912 then false else n134
  let n731 := if n912 then false else n135
  let n733 := if n912 then false else n136
  let n735 := if n912 then false else n137
  let n737 := if n912 then false else n138
  let n739 := if n912 then false else n139
  let n741 := if n912 then false else n140
  let n743 := if n912 then false else n141
  let n745 := if n912 then false else n142
  let n747 := if n912 then false else n143
  let n749 := if n912 then false else n144
  let n751 := if n912 then false else n145
  let n753 := if n912 then false else n146
  let n755 := if n912 then false else n147
  let n757 := if n912 then false else n148
  let n759 := if n912 then false else n149
  let n761 := if n912 then false else n150
  let n763 := if n912 then false else n151
  let n765 := if n912 then false else n152
  let n767 := if n912 then false else n153
  let n769 := if n912 then false else n154
  let n771 := if n912 then false else n155
  let n773 := if n912 then false else n156
  let n775 := if n912 then false else n157
  let n841 := !n912
  let n625 := if n909 then false else n162
  let n627 := if n909 then false else n163
  let n629 := if n909 then false else n164
  let n631 := if n909 then false else n165
  let n633 := if n909 then false else n166
  let n635 := if n909 then false else n167
  let n637 := if n909 then false else n168
  let n639 := if n909 then false else n169
  let n641 := if n909 then false else n170
  let n643 := if n909 then false else n171
  let n645 := if n909 then false else n172
  let n647 := if n909 then false else n173
  let n649 := if n909 then false else n174
  let n651 := if n909 then false else n175
  let n653 := if n909 then false else n176
  let n655 := if n909 then false else n177
  let n657 := if n909 then false else n178
  let n659 := if n909 then false else n179
  let n661 := if n909 then false else n180
  let n663 := if n909 then false else n181
  let n665 := if n909 then false else n182
  let n667 := if n909 then false else n183
  let n669 := if n909 then false else n184
  let n671 := if n909 then false else n185
  let n673 := if n909 then false else n186
  let n675 := if n909 then false else n187
  let n677 := if n909 then false else n188
  let n679 := if n909 then false else n189
  let n681 := if n909 then false else n190
  let n683 := if n909 then false else n191
  let n685 := if n909 then false else n192
  let n687 := if n909 then false else n193
  let n689 := if n909 then false else n194
  let n691 := if n909 then false else n195
  let n693 := if n909 then false else n196
  let n695 := if n909 then false else n197
  let n697 := if n909 then false else n198
  let n699 := if n909 then false else n199
  let n839 := !n909
  let n549 := if n906 then false else n204
  let n551 := if n906 then false else n205
  let n553 := if n906 then false else n206
  let n555 := if n906 then false else n207
  let n557 := if n906 then false else n208
  let n559 := if n906 then false else n209
  let n561 := if n906 then false else n210
  let n563 := if n906 then false else n211
  let n565 := if n906 then false else n212
  let n567 := if n906 then false else n213
  let n569 := if n906 then false else n214
  let n571 := if n906 then false else n215
  let n573 := if n906 then false else n216
  let n575 := if n906 then false else n217
  let n577 := if n906 then false else n218
  let n579 := if n906 then false else n219
  let n581 := if n906 then false else n220
  let n583 := if n906 then false else n221
  let n585 := if n906 then false else n222
  let n587 := if n906 then false else n223
  let n589 := if n906 then false else n224
  let n591 := if n906 then false else n225
  let n593 := if n906 then false else n226
  let n595 := if n906 then false else n227
  let n597 := if n906 then false else n228
  let n599 := if n906 then false else n229
  let n601 := if n906 then false else n230
  let n603 := if n906 then false else n231
  let n605 := if n906 then false else n232
  let n607 := if n906 then false else n233
  let n609 := if n906 then false else n234
  let n611 := if n906 then false else n235
  let n613 := if n906 then false else n236
  let n615 := if n906 then false else n237
  let n617 := if n906 then false else n238
  let n619 := if n906 then false else n239
  let n621 := if n906 then false else n240
  let n623 := if n906 then false else n241
  let n838 := !n906
  let n473 := if n903 then false else n246
  let n475 := if n903 then false else n247
  let n477 := if n903 then false else n248
  let n479 := if n903 then false else n249
  let n481 := if n903 then false else n250
  let n483 := if n903 then false else n251
  let n485 := if n903 then false else n252
  let n487 := if n903 then false else n253
  let n489 := if n903 then false else n254
  let n491 := if n903 then false else n255
  let n493 := if n903 then false else n256
  let n495 := if n903 then false else n257
  let n497 := if n903 then false else n258
  let n499 := if n903 then false else n259
  let n501 := if n903 then false else n260
  let n503 := if n903 then false else n261
  let n505 := if n903 then false else n262
  let n507 := if n903 then false else n263
  let n509 := if n903 then false else n264
  let n511 := if n903 then false else n265
  let n513 := if n903 then false else n266
  let n515 := if n903 then false else n267
  let n517 := if n903 then false else n268
  let n519 := if n903 then false else n269
  let n521 := if n903 then false else n270
  let n523 := if n903 then false else n271
  let n525 := if n903 then false else n272
  let n527 := if n903 then false else n273
  let n529 := if n903 then false else n274
  let n531 := if n903 then false else n275
  let n533 := if n903 then false else n276
  let n535 := if n903 then false else n277
  let n537 := if n903 then false else n278
  let n539 := if n903 then false else n279
  let n541 := if n903 then false else n280
  let n543 := if n903 then false else n281
  let n545 := if n903 then false else n282
  let n547 := if n903 then false else n283
  let n836 := !n903
  let n359 := if n900 then false else n288
  let n362 := if n900 then false else n289
  let n365 := if n900 then false else n290
  let n368 := if n900 then false else n291
  let n371 := if n900 then false else n292
  let n374 := if n900 then false else n293
  let n377 := if n900 then false else n294
  let n380 := if n900 then false else n295
  let n383 := if n900 then false else n296
  let n386 := if n900 then false else n297
  let n389 := if n900 then false else n298
  let n392 := if n900 then false else n299
  let n395 := if n900 then false else n300
  let n398 := if n900 then false else n301
  let n401 := if n900 then false else n302
  let n404 := if n900 then false else n303
  let n407 := if n900 then false else n304
  let n410 := if n900 then false else n305
  let n413 := if n900 then false else n306
  let n416 := if n900 then false else n307
  let n419 := if n900 then false else n308
  let n422 := if n900 then false else n309
  let n425 := if n900 then false else n310
  let n428 := if n900 then false else n311
  let n431 := if n900 then false else n312
  let n434 := if n900 then false else n313
  let n437 := if n900 then false else n314
  let n440 := if n900 then false else n315
  let n443 := if n900 then false else n316
  let n446 := if n900 then false else n317
  let n449 := if n900 then false else n318
  let n452 := if n900 then false else n319
  let n455 := if n900 then false else n320
  let n458 := if n900 then false else n321
  let n461 := if n900 then false else n322
  let n464 := if n900 then false else n323
  let n467 := if n900 then false else n324
  let n470 := if n900 then false else n325
  let n835 := !n900
  let n783 := !n857
  let n785 := !n854
  let n939 := if n857 then n854 else false
  let n786 := !n851
  let n782 := !n848
  let n937 := if n848 then n921 else true
  let n355 := n354 || n30
  let n624 := n700 || n701
  let n626 := n702 || n703
  let n628 := n704 || n705
  let n630 := n706 || n707
  let n632 := n708 || n709
  let n634 := n710 || n711
  let n636 := n712 || n713
  let n638 := n714 || n715
  let n640 := n716 || n717
  let n642 := n718 || n719
  let n644 := n720 || n721
  let n646 := n722 || n723
  let n648 := n724 || n725
  let n650 := n726 || n727
  let n652 := n728 || n729
  let n654 := n730 || n731
  let n656 := n732 || n733
  let n658 := n734 || n735
  let n660 := n736 || n737
  let n662 := n738 || n739
  let n664 := n740 || n741
  let n666 := n742 || n743
  let n668 := n744 || n745
  let n670 := n746 || n747
  let n672 := n748 || n749
  let n674 := n750 || n751
  let n676 := n752 || n753
  let n678 := n754 || n755
  let n680 := n756 || n757
  let n682 := n758 || n759
  let n684 := n760 || n761
  let n686 := n762 || n763
  let n688 := n764 || n765
  let n690 := n766 || n767
  let n692 := n768 || n769
  let n694 := n770 || n771
  let n696 := n772 || n773
  let n698 := n774 || n775
  let n843 := n841 || n842
  let n840 := n838 || n839
  let n837 := n835 || n836
  let n938 := if n857 then n785 else false
  let n784 := n785 || n786
  let n831 := !n355
  let n931 := n355 || n925
  let n934 := n355 || n926
  let n548 := n624 || n625
  let n550 := n626 || n627
  let n552 := n628 || n629
  let n554 := n630 || n631
  let n556 := n632 || n633
  let n558 := n634 || n635
  let n560 := n636 || n637
  let n562 := n638 || n639
  let n564 := n640 || n641
  let n566 := n642 || n643
  let n568 := n644 || n645
  let n570 := n646 || n647
  let n572 := n648 || n649
  let n574 := n650 || n651
  let n576 := n652 || n653
  let n578 := n654 || n655
  let n580 := n656 || n657
  let n582 := n658 || n659
  let n584 := n660 || n661
  let n586 := n662 || n663
  let n588 := n664 || n665
  let n590 := n666 || n667
  let n592 := n668 || n669
  let n594 := n670 || n671
  let n596 := n672 || n673
  let n598 := n674 || n675
  let n600 := n676 || n677
  let n602 := n678 || n679
  let n604 := n680 || n681
  let n606 := n682 || n683
  let n608 := n684 || n685
  let n610 := n686 || n687
  let n612 := n688 || n689
  let n614 := n690 || n691
  let n616 := n692 || n693
  let n618 := n694 || n695
  let n620 := n696 || n697
  let n622 := n698 || n699
  let n844 := n837 || n840
  let n781 := n783 || n784
  let n832 := n33 && n831
  let n472 := n548 || n549
  let n474 := n550 || n551
  let n476 := n552 || n553
  let n478 := n554 || n555
  let n480 := n556 || n557
  let n482 := n558 || n559
  let n484 := n560 || n561
  let n486 := n562 || n563
  let n488 := n564 || n565
  let n490 := n566 || n567
  let n492 := n568 || n569
  let n494 := n570 || n571
  let n496 := n572 || n573
  let n498 := n574 || n575
  let n500 := n576 || n577
  let n502 := n578 || n579
  let n504 := n580 || n581
  let n506 := n582 || n583
  let n508 := n584 || n585
  let n510 := n586 || n587
  let n512 := n588 || n589
  let n514 := n590 || n591
  let n516 := n592 || n593
  let n518 := n594 || n595
  let n520 := n596 || n597
  let n522 := n598 || n599
  let n524 := n600 || n601
  let n526 := n602 || n603
  let n528 := n604 || n605
  let n530 := n606 || n607
  let n532 := n608 || n609
  let n534 := n610 || n611
  let n536 := n612 || n613
  let n538 := n614 || n615
  let n540 := n616 || n617
  let n542 := n618 || n619
  let n544 := n620 || n621
  let n546 := n622 || n623
  let n845 := n844 || n843
  let n779 := n781 || n782
  let n825 := if n781 then n938 else n937
  let n827 := if n781 then n939 else n782
  let n829 := if n781 then false else n848
  let n922 := !n832
  let n358 := n472 || n473
  let n361 := n474 || n475
  let n364 := n476 || n477
  let n367 := n478 || n479
  let n370 := n480 || n481
  let n373 := n482 || n483
  let n376 := n484 || n485
  let n379 := n486 || n487
  let n382 := n488 || n489
  let n385 := n490 || n491
  let n388 := n492 || n493
  let n391 := n494 || n495
  let n394 := n496 || n497
  let n397 := n498 || n499
  let n400 := n500 || n501
  let n403 := n502 || n503
  let n406 := n504 || n505
  let n409 := n506 || n507
  let n412 := n508 || n509
  let n415 := n510 || n511
  let n418 := n512 || n513
  let n421 := n514 || n515
  let n424 := n516 || n517
  let n427 := n518 || n519
  let n430 := n520 || n521
  let n433 := n522 || n523
  let n436 := n524 || n525
  let n439 := n526 || n527
  let n442 := n528 || n529
  let n445 := n530 || n531
  let n448 := n532 || n533
  let n451 := n534 || n535
  let n454 := n536 || n537
  let n457 := n538 || n539
  let n460 := n540 || n541
  let n463 := n542 || n543
  let n466 := n544 || n545
  let n469 := n546 || n547
  let n776 := n779 || n780
  let n826 := n825 != n36
  let n828 := n827 != n37
  let n830 := n829 != n38
  let n929 := n922 || n834
  let n360 := n358 || n359
  let n363 := n361 || n362
  let n366 := n364 || n365
  let n369 := n367 || n368
  let n372 := n370 || n371
  let n375 := n373 || n374
  let n378 := n376 || n377
  let n381 := n379 || n380
  let n384 := n382 || n383
  let n387 := n385 || n386
  let n390 := n388 || n389
  let n393 := n391 || n392
  let n396 := n394 || n395
  let n399 := n397 || n398
  let n402 := n400 || n401
  let n405 := n403 || n404
  let n408 := n406 || n407
  let n411 := n409 || n410
  let n414 := n412 || n413
  let n417 := n415 || n416
  let n420 := n418 || n419
  let n423 := n421 || n422
  let n426 := n424 || n425
  let n429 := n427 || n428
  let n432 := n430 || n431
  let n435 := n433 || n434
  let n438 := n436 || n437
  let n441 := n439 || n440
  let n444 := n442 || n443
  let n447 := n445 || n446
  let n450 := n448 || n449
  let n453 := n451 || n452
  let n456 := n454 || n455
  let n459 := n457 || n458
  let n462 := n460 || n461
  let n465 := n463 || n464
  let n468 := n466 || n467
  let n471 := n469 || n470
  let n778 := n776 || n777
  let n895 := n826 || n828
  let n896 := n830 || n39
  let n787 := n360 != n40
  let n788 := n363 != n41
  let n789 := n366 != n42
  let n790 := n369 != n43
  let n791 := n372 != n44
  let n792 := n375 != n45
  let n793 := n378 != n46
  let n794 := n381 != n47
  let n795 := n384 != n48
  let n796 := n387 != n49
  let n797 := n390 != n50
  let n798 := n393 != n51
  let n799 := n396 != n52
  let n800 := n399 != n53
  let n801 := n402 != n54
  let n802 := n405 != n55
  let n803 := n408 != n56
  let n804 := n411 != n57
  let n805 := n414 != n58
  let n806 := n417 != n59
  let n807 := n420 != n60
  let n808 := n423 != n61
  let n809 := n426 != n62
  let n810 := n429 != n63
  let n811 := n432 != n64
  let n812 := n435 != n65
  let n813 := n438 != n66
  let n814 := n441 != n67
  let n815 := n444 != n68
  let n816 := n447 != n69
  let n817 := n450 != n70
  let n818 := n453 != n71
  let n819 := n456 != n72
  let n820 := n459 != n73
  let n821 := n462 != n74
  let n822 := n465 != n75
  let n823 := n468 != n76
  let n824 := n471 != n77
  let n923 := n778 || n845
  let n897 := n895 || n896
  let n858 := n787 || n788
  let n859 := n789 || n790
  let n860 := n791 || n792
  let n861 := n793 || n794
  let n862 := n795 || n796
  let n863 := n797 || n798
  let n864 := n799 || n800
  let n865 := n801 || n802
  let n866 := n803 || n804
  let n867 := n805 || n806
  let n868 := n807 || n808
  let n869 := n809 || n810
  let n870 := n811 || n812
  let n871 := n813 || n814
  let n872 := n815 || n816
  let n873 := n817 || n818
  let n874 := n819 || n820
  let n875 := n821 || n822
  let n876 := n823 || n824
  let n924 := !n923
  let n928 := !n897
  let n877 := n858 || n859
  let n878 := n860 || n861
  let n879 := n862 || n863
  let n880 := n864 || n865
  let n881 := n866 || n867
  let n882 := n868 || n869
  let n883 := n870 || n871
  let n884 := n872 || n873
  let n885 := n874 || n875
  let n930 := n831 || n924
  let n935 := n778 && n928
  let n886 := n877 || n878
  let n887 := n879 || n880
  let n888 := n881 || n882
  let n889 := n883 || n884
  let n890 := n885 || n876
  let n936 := n934 || n935
  let n891 := n886 || n887
  let n892 := n888 || n889
  let n893 := n891 || n892
  let n894 := n893 || n890
  let n927 := !n894
  let n932 := n845 && n927
  let n933 := n931 || n932
  let ev_p0_goal_stable_id := if true && !n936 then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_stable_cache := if true && !n933 then RTL2Lean.Event.failed else .quiet
  let ev_p2_goal_immediate := if true && !n930 then RTL2Lean.Event.failed else .quiet
  let ev_p3_goal_live := if true && !n929 then RTL2Lean.Event.failed else .quiet
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{  }, #[ev_p0_goal_stable_id, ev_p1_goal_stable_cache, ev_p2_goal_immediate, ev_p3_goal_live], #[true, true, true, true]⟩)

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

def p0_goal_stable_id_holds (frame : Frame) : Prop := frame.events[0]! ≠ .failed
def p0_goal_stable_id_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p0_goal_stable_id_holds f
def p0_goal_stable_id_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p0_goal_stable_id_holds (frameAt s inputs n)

def p1_goal_stable_cache_holds (frame : Frame) : Prop := frame.events[1]! ≠ .failed
def p1_goal_stable_cache_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p1_goal_stable_cache_holds f
def p1_goal_stable_cache_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p1_goal_stable_cache_holds (frameAt s inputs n)

def p2_goal_immediate_holds (frame : Frame) : Prop := frame.events[2]! ≠ .failed
def p2_goal_immediate_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p2_goal_immediate_holds f
def p2_goal_immediate_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p2_goal_immediate_holds (frameAt s inputs n)

def p3_goal_live_holds (frame : Frame) : Prop := frame.events[3]! ≠ .failed
def p3_goal_live_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p3_goal_live_holds f
def p3_goal_live_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p3_goal_live_holds (frameAt s inputs n)

end Model
