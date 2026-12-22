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
  «observations» : BitVec 64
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
  let n375 := !n20
  let n376 := !n19
  let n377 := !n24
  let n378 := !n23
  let n379 := !n5
  let n380 := !n2
  let n381 := !n9
  let n382 := !n6
  let n383 := !n13
  let n384 := !n10
  let n385 := !n17
  let n386 := !n14
  let n387 := !n21
  let n388 := !n18
  let n389 := !n25
  let n390 := !n22
  let n391 := !n4
  let n392 := !n3
  let n393 := !n8
  let n394 := !n7
  let n395 := !n12
  let n396 := !n11
  let n397 := !n16
  let n398 := !n15
  let n402 := n26 || n27
  let n835 := !n32
  let n925 := !n35
  let n926 := !n34
  let n920 := n375 || n21
  let n919 := n18 || n376
  let n917 := n377 || n25
  let n916 := n22 || n378
  let n914 := n4 || n379
  let n913 := n380 || n3
  let n911 := n8 || n381
  let n910 := n382 || n7
  let n908 := n12 || n383
  let n907 := n384 || n11
  let n905 := n16 || n385
  let n904 := n386 || n15
  let n902 := n20 || n387
  let n901 := n388 || n19
  let n899 := n24 || n389
  let n898 := n390 || n23
  let n856 := n391 || n5
  let n855 := n2 || n392
  let n853 := n393 || n9
  let n852 := n6 || n394
  let n850 := n395 || n13
  let n849 := n10 || n396
  let n847 := n397 || n17
  let n846 := n14 || n398
  let n401 := n402 || n28
  let n330 := n31 && n835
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
  let n399 := n401 || n29
  let n786 := !n921
  let n784 := !n918
  let n707 := if n915 then false else n78
  let n709 := if n915 then false else n79
  let n711 := if n915 then false else n80
  let n713 := if n915 then false else n81
  let n715 := if n915 then false else n82
  let n717 := if n915 then false else n83
  let n719 := if n915 then false else n84
  let n721 := if n915 then false else n85
  let n723 := if n915 then false else n86
  let n725 := if n915 then false else n87
  let n727 := if n915 then false else n88
  let n729 := if n915 then false else n89
  let n731 := if n915 then false else n90
  let n733 := if n915 then false else n91
  let n735 := if n915 then false else n92
  let n737 := if n915 then false else n93
  let n739 := if n915 then false else n94
  let n741 := if n915 then false else n95
  let n743 := if n915 then false else n96
  let n745 := if n915 then false else n97
  let n747 := if n915 then false else n98
  let n749 := if n915 then false else n99
  let n751 := if n915 then false else n100
  let n753 := if n915 then false else n101
  let n755 := if n915 then false else n102
  let n757 := if n915 then false else n103
  let n759 := if n915 then false else n104
  let n761 := if n915 then false else n105
  let n763 := if n915 then false else n106
  let n765 := if n915 then false else n107
  let n767 := if n915 then false else n108
  let n769 := if n915 then false else n109
  let n771 := if n915 then false else n110
  let n773 := if n915 then false else n111
  let n775 := if n915 then false else n112
  let n777 := if n915 then false else n113
  let n779 := if n915 then false else n114
  let n781 := if n915 then false else n115
  let n843 := !n915
  let n708 := if n912 then false else n120
  let n710 := if n912 then false else n121
  let n712 := if n912 then false else n122
  let n714 := if n912 then false else n123
  let n716 := if n912 then false else n124
  let n718 := if n912 then false else n125
  let n720 := if n912 then false else n126
  let n722 := if n912 then false else n127
  let n724 := if n912 then false else n128
  let n726 := if n912 then false else n129
  let n728 := if n912 then false else n130
  let n730 := if n912 then false else n131
  let n732 := if n912 then false else n132
  let n734 := if n912 then false else n133
  let n736 := if n912 then false else n134
  let n738 := if n912 then false else n135
  let n740 := if n912 then false else n136
  let n742 := if n912 then false else n137
  let n744 := if n912 then false else n138
  let n746 := if n912 then false else n139
  let n748 := if n912 then false else n140
  let n750 := if n912 then false else n141
  let n752 := if n912 then false else n142
  let n754 := if n912 then false else n143
  let n756 := if n912 then false else n144
  let n758 := if n912 then false else n145
  let n760 := if n912 then false else n146
  let n762 := if n912 then false else n147
  let n764 := if n912 then false else n148
  let n766 := if n912 then false else n149
  let n768 := if n912 then false else n150
  let n770 := if n912 then false else n151
  let n772 := if n912 then false else n152
  let n774 := if n912 then false else n153
  let n776 := if n912 then false else n154
  let n778 := if n912 then false else n155
  let n780 := if n912 then false else n156
  let n782 := if n912 then false else n157
  let n842 := !n912
  let n632 := if n909 then false else n162
  let n634 := if n909 then false else n163
  let n636 := if n909 then false else n164
  let n638 := if n909 then false else n165
  let n640 := if n909 then false else n166
  let n642 := if n909 then false else n167
  let n644 := if n909 then false else n168
  let n646 := if n909 then false else n169
  let n648 := if n909 then false else n170
  let n650 := if n909 then false else n171
  let n652 := if n909 then false else n172
  let n654 := if n909 then false else n173
  let n656 := if n909 then false else n174
  let n658 := if n909 then false else n175
  let n660 := if n909 then false else n176
  let n662 := if n909 then false else n177
  let n664 := if n909 then false else n178
  let n666 := if n909 then false else n179
  let n668 := if n909 then false else n180
  let n670 := if n909 then false else n181
  let n672 := if n909 then false else n182
  let n674 := if n909 then false else n183
  let n676 := if n909 then false else n184
  let n678 := if n909 then false else n185
  let n680 := if n909 then false else n186
  let n682 := if n909 then false else n187
  let n684 := if n909 then false else n188
  let n686 := if n909 then false else n189
  let n688 := if n909 then false else n190
  let n690 := if n909 then false else n191
  let n692 := if n909 then false else n192
  let n694 := if n909 then false else n193
  let n696 := if n909 then false else n194
  let n698 := if n909 then false else n195
  let n700 := if n909 then false else n196
  let n702 := if n909 then false else n197
  let n704 := if n909 then false else n198
  let n706 := if n909 then false else n199
  let n840 := !n909
  let n556 := if n906 then false else n204
  let n558 := if n906 then false else n205
  let n560 := if n906 then false else n206
  let n562 := if n906 then false else n207
  let n564 := if n906 then false else n208
  let n566 := if n906 then false else n209
  let n568 := if n906 then false else n210
  let n570 := if n906 then false else n211
  let n572 := if n906 then false else n212
  let n574 := if n906 then false else n213
  let n576 := if n906 then false else n214
  let n578 := if n906 then false else n215
  let n580 := if n906 then false else n216
  let n582 := if n906 then false else n217
  let n584 := if n906 then false else n218
  let n586 := if n906 then false else n219
  let n588 := if n906 then false else n220
  let n590 := if n906 then false else n221
  let n592 := if n906 then false else n222
  let n594 := if n906 then false else n223
  let n596 := if n906 then false else n224
  let n598 := if n906 then false else n225
  let n600 := if n906 then false else n226
  let n602 := if n906 then false else n227
  let n604 := if n906 then false else n228
  let n606 := if n906 then false else n229
  let n608 := if n906 then false else n230
  let n610 := if n906 then false else n231
  let n612 := if n906 then false else n232
  let n614 := if n906 then false else n233
  let n616 := if n906 then false else n234
  let n618 := if n906 then false else n235
  let n620 := if n906 then false else n236
  let n622 := if n906 then false else n237
  let n624 := if n906 then false else n238
  let n626 := if n906 then false else n239
  let n628 := if n906 then false else n240
  let n630 := if n906 then false else n241
  let n839 := !n906
  let n480 := if n903 then false else n246
  let n482 := if n903 then false else n247
  let n484 := if n903 then false else n248
  let n486 := if n903 then false else n249
  let n488 := if n903 then false else n250
  let n490 := if n903 then false else n251
  let n492 := if n903 then false else n252
  let n494 := if n903 then false else n253
  let n496 := if n903 then false else n254
  let n498 := if n903 then false else n255
  let n500 := if n903 then false else n256
  let n502 := if n903 then false else n257
  let n504 := if n903 then false else n258
  let n506 := if n903 then false else n259
  let n508 := if n903 then false else n260
  let n510 := if n903 then false else n261
  let n512 := if n903 then false else n262
  let n514 := if n903 then false else n263
  let n516 := if n903 then false else n264
  let n518 := if n903 then false else n265
  let n520 := if n903 then false else n266
  let n522 := if n903 then false else n267
  let n524 := if n903 then false else n268
  let n526 := if n903 then false else n269
  let n528 := if n903 then false else n270
  let n530 := if n903 then false else n271
  let n532 := if n903 then false else n272
  let n534 := if n903 then false else n273
  let n536 := if n903 then false else n274
  let n538 := if n903 then false else n275
  let n540 := if n903 then false else n276
  let n542 := if n903 then false else n277
  let n544 := if n903 then false else n278
  let n546 := if n903 then false else n279
  let n548 := if n903 then false else n280
  let n550 := if n903 then false else n281
  let n552 := if n903 then false else n282
  let n554 := if n903 then false else n283
  let n837 := !n903
  let n404 := if n900 then false else n288
  let n406 := if n900 then false else n289
  let n408 := if n900 then false else n290
  let n410 := if n900 then false else n291
  let n412 := if n900 then false else n292
  let n414 := if n900 then false else n293
  let n416 := if n900 then false else n294
  let n418 := if n900 then false else n295
  let n420 := if n900 then false else n296
  let n422 := if n900 then false else n297
  let n424 := if n900 then false else n298
  let n426 := if n900 then false else n299
  let n428 := if n900 then false else n300
  let n430 := if n900 then false else n301
  let n432 := if n900 then false else n302
  let n434 := if n900 then false else n303
  let n436 := if n900 then false else n304
  let n438 := if n900 then false else n305
  let n440 := if n900 then false else n306
  let n442 := if n900 then false else n307
  let n444 := if n900 then false else n308
  let n446 := if n900 then false else n309
  let n448 := if n900 then false else n310
  let n450 := if n900 then false else n311
  let n452 := if n900 then false else n312
  let n454 := if n900 then false else n313
  let n456 := if n900 then false else n314
  let n458 := if n900 then false else n315
  let n460 := if n900 then false else n316
  let n462 := if n900 then false else n317
  let n464 := if n900 then false else n318
  let n466 := if n900 then false else n319
  let n468 := if n900 then false else n320
  let n470 := if n900 then false else n321
  let n472 := if n900 then false else n322
  let n474 := if n900 then false else n323
  let n476 := if n900 then false else n324
  let n478 := if n900 then false else n325
  let n836 := !n900
  let n789 := !n857
  let n791 := !n854
  let n939 := if n857 then n854 else false
  let n792 := !n851
  let n788 := !n848
  let n937 := if n848 then n921 else true
  let n400 := n399 || n30
  let n631 := n707 || n708
  let n633 := n709 || n710
  let n635 := n711 || n712
  let n637 := n713 || n714
  let n639 := n715 || n716
  let n641 := n717 || n718
  let n643 := n719 || n720
  let n645 := n721 || n722
  let n647 := n723 || n724
  let n649 := n725 || n726
  let n651 := n727 || n728
  let n653 := n729 || n730
  let n655 := n731 || n732
  let n657 := n733 || n734
  let n659 := n735 || n736
  let n661 := n737 || n738
  let n663 := n739 || n740
  let n665 := n741 || n742
  let n667 := n743 || n744
  let n669 := n745 || n746
  let n671 := n747 || n748
  let n673 := n749 || n750
  let n675 := n751 || n752
  let n677 := n753 || n754
  let n679 := n755 || n756
  let n681 := n757 || n758
  let n683 := n759 || n760
  let n685 := n761 || n762
  let n687 := n763 || n764
  let n689 := n765 || n766
  let n691 := n767 || n768
  let n693 := n769 || n770
  let n695 := n771 || n772
  let n697 := n773 || n774
  let n699 := n775 || n776
  let n701 := n777 || n778
  let n703 := n779 || n780
  let n705 := n781 || n782
  let n844 := n842 || n843
  let n841 := n839 || n840
  let n838 := n836 || n837
  let n938 := if n857 then n791 else false
  let n790 := n791 || n792
  let n834 := !n400
  let n931 := n400 || n925
  let n934 := n400 || n926
  let n555 := n631 || n632
  let n557 := n633 || n634
  let n559 := n635 || n636
  let n561 := n637 || n638
  let n563 := n639 || n640
  let n565 := n641 || n642
  let n567 := n643 || n644
  let n569 := n645 || n646
  let n571 := n647 || n648
  let n573 := n649 || n650
  let n575 := n651 || n652
  let n577 := n653 || n654
  let n579 := n655 || n656
  let n581 := n657 || n658
  let n583 := n659 || n660
  let n585 := n661 || n662
  let n587 := n663 || n664
  let n589 := n665 || n666
  let n591 := n667 || n668
  let n593 := n669 || n670
  let n595 := n671 || n672
  let n597 := n673 || n674
  let n599 := n675 || n676
  let n601 := n677 || n678
  let n603 := n679 || n680
  let n605 := n681 || n682
  let n607 := n683 || n684
  let n609 := n685 || n686
  let n611 := n687 || n688
  let n613 := n689 || n690
  let n615 := n691 || n692
  let n617 := n693 || n694
  let n619 := n695 || n696
  let n621 := n697 || n698
  let n623 := n699 || n700
  let n625 := n701 || n702
  let n627 := n703 || n704
  let n629 := n705 || n706
  let n845 := n838 || n841
  let n787 := n789 || n790
  let n331 := n33 && n834
  let n479 := n555 || n556
  let n481 := n557 || n558
  let n483 := n559 || n560
  let n485 := n561 || n562
  let n487 := n563 || n564
  let n489 := n565 || n566
  let n491 := n567 || n568
  let n493 := n569 || n570
  let n495 := n571 || n572
  let n497 := n573 || n574
  let n499 := n575 || n576
  let n501 := n577 || n578
  let n503 := n579 || n580
  let n505 := n581 || n582
  let n507 := n583 || n584
  let n509 := n585 || n586
  let n511 := n587 || n588
  let n513 := n589 || n590
  let n515 := n591 || n592
  let n517 := n593 || n594
  let n519 := n595 || n596
  let n521 := n597 || n598
  let n523 := n599 || n600
  let n525 := n601 || n602
  let n527 := n603 || n604
  let n529 := n605 || n606
  let n531 := n607 || n608
  let n533 := n609 || n610
  let n535 := n611 || n612
  let n537 := n613 || n614
  let n539 := n615 || n616
  let n541 := n617 || n618
  let n543 := n619 || n620
  let n545 := n621 || n622
  let n547 := n623 || n624
  let n549 := n625 || n626
  let n551 := n627 || n628
  let n553 := n629 || n630
  let n370 := n845 || n844
  let n371 := if n787 then n938 else n937
  let n372 := if n787 then n939 else n788
  let n373 := if n787 then false else n848
  let n785 := n787 || n788
  let n922 := !n331
  let n403 := n479 || n480
  let n405 := n481 || n482
  let n407 := n483 || n484
  let n409 := n485 || n486
  let n411 := n487 || n488
  let n413 := n489 || n490
  let n415 := n491 || n492
  let n417 := n493 || n494
  let n419 := n495 || n496
  let n421 := n497 || n498
  let n423 := n499 || n500
  let n425 := n501 || n502
  let n427 := n503 || n504
  let n429 := n505 || n506
  let n431 := n507 || n508
  let n433 := n509 || n510
  let n435 := n511 || n512
  let n437 := n513 || n514
  let n439 := n515 || n516
  let n441 := n517 || n518
  let n443 := n519 || n520
  let n445 := n521 || n522
  let n447 := n523 || n524
  let n449 := n525 || n526
  let n451 := n527 || n528
  let n453 := n529 || n530
  let n455 := n531 || n532
  let n457 := n533 || n534
  let n459 := n535 || n536
  let n461 := n537 || n538
  let n463 := n539 || n540
  let n465 := n541 || n542
  let n467 := n543 || n544
  let n469 := n545 || n546
  let n471 := n547 || n548
  let n473 := n549 || n550
  let n475 := n551 || n552
  let n477 := n553 || n554
  let n831 := n371 != n36
  let n832 := n372 != n37
  let n833 := n373 != n38
  let n783 := n785 || n786
  let n929 := n922 || n330
  let n332 := n403 || n404
  let n333 := n405 || n406
  let n334 := n407 || n408
  let n335 := n409 || n410
  let n336 := n411 || n412
  let n337 := n413 || n414
  let n338 := n415 || n416
  let n339 := n417 || n418
  let n340 := n419 || n420
  let n341 := n421 || n422
  let n342 := n423 || n424
  let n343 := n425 || n426
  let n344 := n427 || n428
  let n345 := n429 || n430
  let n346 := n431 || n432
  let n347 := n433 || n434
  let n348 := n435 || n436
  let n349 := n437 || n438
  let n350 := n439 || n440
  let n351 := n441 || n442
  let n352 := n443 || n444
  let n353 := n445 || n446
  let n354 := n447 || n448
  let n355 := n449 || n450
  let n356 := n451 || n452
  let n357 := n453 || n454
  let n358 := n455 || n456
  let n359 := n457 || n458
  let n360 := n459 || n460
  let n361 := n461 || n462
  let n362 := n463 || n464
  let n363 := n465 || n466
  let n364 := n467 || n468
  let n365 := n469 || n470
  let n366 := n471 || n472
  let n367 := n473 || n474
  let n368 := n475 || n476
  let n369 := n477 || n478
  let n895 := n831 || n832
  let n896 := n833 || n39
  let n374 := n783 || n784
  let n793 := n332 != n40
  let n794 := n333 != n41
  let n795 := n334 != n42
  let n796 := n335 != n43
  let n797 := n336 != n44
  let n798 := n337 != n45
  let n799 := n338 != n46
  let n800 := n339 != n47
  let n801 := n340 != n48
  let n802 := n341 != n49
  let n803 := n342 != n50
  let n804 := n343 != n51
  let n805 := n344 != n52
  let n806 := n345 != n53
  let n807 := n346 != n54
  let n808 := n347 != n55
  let n809 := n348 != n56
  let n810 := n349 != n57
  let n811 := n350 != n58
  let n812 := n351 != n59
  let n813 := n352 != n60
  let n814 := n353 != n61
  let n815 := n354 != n62
  let n816 := n355 != n63
  let n817 := n356 != n64
  let n818 := n357 != n65
  let n819 := n358 != n66
  let n820 := n359 != n67
  let n821 := n360 != n68
  let n822 := n361 != n69
  let n823 := n362 != n70
  let n824 := n363 != n71
  let n825 := n364 != n72
  let n826 := n365 != n73
  let n827 := n366 != n74
  let n828 := n367 != n75
  let n829 := n368 != n76
  let n830 := n369 != n77
  let n897 := n895 || n896
  let n923 := n374 || n370
  let n858 := n793 || n794
  let n859 := n795 || n796
  let n860 := n797 || n798
  let n861 := n799 || n800
  let n862 := n801 || n802
  let n863 := n803 || n804
  let n864 := n805 || n806
  let n865 := n807 || n808
  let n866 := n809 || n810
  let n867 := n811 || n812
  let n868 := n813 || n814
  let n869 := n815 || n816
  let n870 := n817 || n818
  let n871 := n819 || n820
  let n872 := n821 || n822
  let n873 := n823 || n824
  let n874 := n825 || n826
  let n875 := n827 || n828
  let n876 := n829 || n830
  let n928 := !n897
  let n924 := !n923
  let n877 := n858 || n859
  let n878 := n860 || n861
  let n879 := n862 || n863
  let n880 := n864 || n865
  let n881 := n866 || n867
  let n882 := n868 || n869
  let n883 := n870 || n871
  let n884 := n872 || n873
  let n885 := n874 || n875
  let n935 := n374 && n928
  let n930 := n834 || n924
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
  let n932 := n370 && n927
  let n933 := n931 || n932
  let ev_p0_goal_stable_id := if true && !n936 then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_stable_cache := if true && !n933 then RTL2Lean.Event.failed else .quiet
  let ev_p2_goal_immediate := if true && !n930 then RTL2Lean.Event.failed else .quiet
  let ev_p3_goal_live := if true && !n929 then RTL2Lean.Event.failed else .quiet
  let next : State := { regs := BitVec.ofNat _ (RTL2Lean.pack []) }
  (next, ⟨{ «observations» := BitVec.ofNat _ (RTL2Lean.pack [n330, n331, n332, n333, n334, n335, n336, n337, n338, n339, n340, n341, n342, n343, n344, n345, n346, n347, n348, n349, n350, n351, n352, n353, n354, n355, n356, n357, n358, n359, n360, n361, n362, n363, n364, n365, n366, n367, n368, n369, n370, n371, n372, n373, false, n374, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false]) }, #[ev_p0_goal_stable_id, ev_p1_goal_stable_cache, ev_p2_goal_immediate, ev_p3_goal_live], #[true, true, true, true]⟩)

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
