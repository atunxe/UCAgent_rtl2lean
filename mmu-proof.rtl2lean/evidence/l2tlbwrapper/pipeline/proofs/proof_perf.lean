import Support
set_option maxRecDepth 8192
set_option maxHeartbeats 0
open Projection
namespace RTL2LeanProofs
private theorem repack : ∀ x : BitVec 6, BitVec.ofNat 6 (RTL2Lean.pack [x.getLsbD 0, x.getLsbD 1, x.getLsbD 2, x.getLsbD 3, x.getLsbD 4, x.getLsbD 5]) = x := by native_decide
theorem lean_goal_perf : RTL2LeanGoals.goal_perf := by
  intro s a b c
  repeat' apply And.intro
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 1, (Model.step (Model.step s a).1 b).1.regs.getLsbD 2, (Model.step (Model.step s a).1 b).1.regs.getLsbD 3, (Model.step (Model.step s a).1 b).1.regs.getLsbD 4, (Model.step (Model.step s a).1 b).1.regs.getLsbD 5, (Model.step (Model.step s a).1 b).1.regs.getLsbD 6]) = _
    rw [stepBit _ _ 1 (by decide), stepBit _ _ 2 (by decide), stepBit _ _ 3 (by decide), stepBit _ _ 4 (by decide), stepBit _ _ 5 (by decide), stepBit _ _ 6 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 211, (Model.step s a).1.regs.getLsbD 212, (Model.step s a).1.regs.getLsbD 213, (Model.step s a).1.regs.getLsbD 214, (Model.step s a).1.regs.getLsbD 215, (Model.step s a).1.regs.getLsbD 216]) = _
    rw [stepBit _ _ 211 (by decide), stepBit _ _ 212 (by decide), stepBit _ _ 213 (by decide), stepBit _ _ 214 (by decide), stepBit _ _ 215 (by decide), stepBit _ _ 216 (by decide)]
    exact repack a._ptw_io_perf_0_value
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 7, (Model.step (Model.step s a).1 b).1.regs.getLsbD 8, (Model.step (Model.step s a).1 b).1.regs.getLsbD 9, (Model.step (Model.step s a).1 b).1.regs.getLsbD 10, (Model.step (Model.step s a).1 b).1.regs.getLsbD 11, (Model.step (Model.step s a).1 b).1.regs.getLsbD 12]) = _
    rw [stepBit _ _ 7 (by decide), stepBit _ _ 8 (by decide), stepBit _ _ 9 (by decide), stepBit _ _ 10 (by decide), stepBit _ _ 11 (by decide), stepBit _ _ 12 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 205, (Model.step s a).1.regs.getLsbD 206, (Model.step s a).1.regs.getLsbD 207, (Model.step s a).1.regs.getLsbD 208, (Model.step s a).1.regs.getLsbD 209, (Model.step s a).1.regs.getLsbD 210]) = _
    rw [stepBit _ _ 205 (by decide), stepBit _ _ 206 (by decide), stepBit _ _ 207 (by decide), stepBit _ _ 208 (by decide), stepBit _ _ 209 (by decide), stepBit _ _ 210 (by decide)]
    exact repack a._ptw_io_perf_1_value
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 13, (Model.step (Model.step s a).1 b).1.regs.getLsbD 14, (Model.step (Model.step s a).1 b).1.regs.getLsbD 15, (Model.step (Model.step s a).1 b).1.regs.getLsbD 16, (Model.step (Model.step s a).1 b).1.regs.getLsbD 17, (Model.step (Model.step s a).1 b).1.regs.getLsbD 18]) = _
    rw [stepBit _ _ 13 (by decide), stepBit _ _ 14 (by decide), stepBit _ _ 15 (by decide), stepBit _ _ 16 (by decide), stepBit _ _ 17 (by decide), stepBit _ _ 18 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 199, (Model.step s a).1.regs.getLsbD 200, (Model.step s a).1.regs.getLsbD 201, (Model.step s a).1.regs.getLsbD 202, (Model.step s a).1.regs.getLsbD 203, (Model.step s a).1.regs.getLsbD 204]) = _
    rw [stepBit _ _ 199 (by decide), stepBit _ _ 200 (by decide), stepBit _ _ 201 (by decide), stepBit _ _ 202 (by decide), stepBit _ _ 203 (by decide), stepBit _ _ 204 (by decide)]
    exact repack a._ptw_io_perf_2_value
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 19, (Model.step (Model.step s a).1 b).1.regs.getLsbD 20, (Model.step (Model.step s a).1 b).1.regs.getLsbD 21, (Model.step (Model.step s a).1 b).1.regs.getLsbD 22, (Model.step (Model.step s a).1 b).1.regs.getLsbD 23, (Model.step (Model.step s a).1 b).1.regs.getLsbD 24]) = _
    rw [stepBit _ _ 19 (by decide), stepBit _ _ 20 (by decide), stepBit _ _ 21 (by decide), stepBit _ _ 22 (by decide), stepBit _ _ 23 (by decide), stepBit _ _ 24 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 193, (Model.step s a).1.regs.getLsbD 194, (Model.step s a).1.regs.getLsbD 195, (Model.step s a).1.regs.getLsbD 196, (Model.step s a).1.regs.getLsbD 197, (Model.step s a).1.regs.getLsbD 198]) = _
    rw [stepBit _ _ 193 (by decide), stepBit _ _ 194 (by decide), stepBit _ _ 195 (by decide), stepBit _ _ 196 (by decide), stepBit _ _ 197 (by decide), stepBit _ _ 198 (by decide)]
    exact repack a._ptw_io_perf_3_value
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 25, (Model.step (Model.step s a).1 b).1.regs.getLsbD 26, (Model.step (Model.step s a).1 b).1.regs.getLsbD 27, (Model.step (Model.step s a).1 b).1.regs.getLsbD 28, (Model.step (Model.step s a).1 b).1.regs.getLsbD 29, (Model.step (Model.step s a).1 b).1.regs.getLsbD 30]) = _
    rw [stepBit _ _ 25 (by decide), stepBit _ _ 26 (by decide), stepBit _ _ 27 (by decide), stepBit _ _ 28 (by decide), stepBit _ _ 29 (by decide), stepBit _ _ 30 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 187, (Model.step s a).1.regs.getLsbD 188, (Model.step s a).1.regs.getLsbD 189, (Model.step s a).1.regs.getLsbD 190, (Model.step s a).1.regs.getLsbD 191, (Model.step s a).1.regs.getLsbD 192]) = _
    rw [stepBit _ _ 187 (by decide), stepBit _ _ 188 (by decide), stepBit _ _ 189 (by decide), stepBit _ _ 190 (by decide), stepBit _ _ 191 (by decide), stepBit _ _ 192 (by decide)]
    exact repack a._ptw_io_perf_4_value
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 31, (Model.step (Model.step s a).1 b).1.regs.getLsbD 32, (Model.step (Model.step s a).1 b).1.regs.getLsbD 33, (Model.step (Model.step s a).1 b).1.regs.getLsbD 34, (Model.step (Model.step s a).1 b).1.regs.getLsbD 35, (Model.step (Model.step s a).1 b).1.regs.getLsbD 36]) = _
    rw [stepBit _ _ 31 (by decide), stepBit _ _ 32 (by decide), stepBit _ _ 33 (by decide), stepBit _ _ 34 (by decide), stepBit _ _ 35 (by decide), stepBit _ _ 36 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 181, (Model.step s a).1.regs.getLsbD 182, (Model.step s a).1.regs.getLsbD 183, (Model.step s a).1.regs.getLsbD 184, (Model.step s a).1.regs.getLsbD 185, (Model.step s a).1.regs.getLsbD 186]) = _
    rw [stepBit _ _ 181 (by decide), stepBit _ _ 182 (by decide), stepBit _ _ 183 (by decide), stepBit _ _ 184 (by decide), stepBit _ _ 185 (by decide), stepBit _ _ 186 (by decide)]
    exact repack a._ptw_io_perf_5_value
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 37, (Model.step (Model.step s a).1 b).1.regs.getLsbD 38, (Model.step (Model.step s a).1 b).1.regs.getLsbD 39, (Model.step (Model.step s a).1 b).1.regs.getLsbD 40, (Model.step (Model.step s a).1 b).1.regs.getLsbD 41, (Model.step (Model.step s a).1 b).1.regs.getLsbD 42]) = _
    rw [stepBit _ _ 37 (by decide), stepBit _ _ 38 (by decide), stepBit _ _ 39 (by decide), stepBit _ _ 40 (by decide), stepBit _ _ 41 (by decide), stepBit _ _ 42 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 175, (Model.step s a).1.regs.getLsbD 176, (Model.step s a).1.regs.getLsbD 177, (Model.step s a).1.regs.getLsbD 178, (Model.step s a).1.regs.getLsbD 179, (Model.step s a).1.regs.getLsbD 180]) = _
    rw [stepBit _ _ 175 (by decide), stepBit _ _ 176 (by decide), stepBit _ _ 177 (by decide), stepBit _ _ 178 (by decide), stepBit _ _ 179 (by decide), stepBit _ _ 180 (by decide)]
    exact repack a._ptw_io_perf_6_value
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 43, (Model.step (Model.step s a).1 b).1.regs.getLsbD 44, (Model.step (Model.step s a).1 b).1.regs.getLsbD 45, (Model.step (Model.step s a).1 b).1.regs.getLsbD 46, (Model.step (Model.step s a).1 b).1.regs.getLsbD 47, (Model.step (Model.step s a).1 b).1.regs.getLsbD 48]) = _
    rw [stepBit _ _ 43 (by decide), stepBit _ _ 44 (by decide), stepBit _ _ 45 (by decide), stepBit _ _ 46 (by decide), stepBit _ _ 47 (by decide), stepBit _ _ 48 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 169, (Model.step s a).1.regs.getLsbD 170, (Model.step s a).1.regs.getLsbD 171, (Model.step s a).1.regs.getLsbD 172, (Model.step s a).1.regs.getLsbD 173, (Model.step s a).1.regs.getLsbD 174]) = _
    rw [stepBit _ _ 169 (by decide), stepBit _ _ 170 (by decide), stepBit _ _ 171 (by decide), stepBit _ _ 172 (by decide), stepBit _ _ 173 (by decide), stepBit _ _ 174 (by decide)]
    exact repack a._ptw_io_perf_7_value
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 49, (Model.step (Model.step s a).1 b).1.regs.getLsbD 50, (Model.step (Model.step s a).1 b).1.regs.getLsbD 51, (Model.step (Model.step s a).1 b).1.regs.getLsbD 52, (Model.step (Model.step s a).1 b).1.regs.getLsbD 53, (Model.step (Model.step s a).1 b).1.regs.getLsbD 54]) = _
    rw [stepBit _ _ 49 (by decide), stepBit _ _ 50 (by decide), stepBit _ _ 51 (by decide), stepBit _ _ 52 (by decide), stepBit _ _ 53 (by decide), stepBit _ _ 54 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 163, (Model.step s a).1.regs.getLsbD 164, (Model.step s a).1.regs.getLsbD 165, (Model.step s a).1.regs.getLsbD 166, (Model.step s a).1.regs.getLsbD 167, (Model.step s a).1.regs.getLsbD 168]) = _
    rw [stepBit _ _ 163 (by decide), stepBit _ _ 164 (by decide), stepBit _ _ 165 (by decide), stepBit _ _ 166 (by decide), stepBit _ _ 167 (by decide), stepBit _ _ 168 (by decide)]
    exact repack a._ptw_io_perf_8_value
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 55, (Model.step (Model.step s a).1 b).1.regs.getLsbD 56, (Model.step (Model.step s a).1 b).1.regs.getLsbD 57, (Model.step (Model.step s a).1 b).1.regs.getLsbD 58, (Model.step (Model.step s a).1 b).1.regs.getLsbD 59, (Model.step (Model.step s a).1 b).1.regs.getLsbD 60]) = _
    rw [stepBit _ _ 55 (by decide), stepBit _ _ 56 (by decide), stepBit _ _ 57 (by decide), stepBit _ _ 58 (by decide), stepBit _ _ 59 (by decide), stepBit _ _ 60 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 157, (Model.step s a).1.regs.getLsbD 158, (Model.step s a).1.regs.getLsbD 159, (Model.step s a).1.regs.getLsbD 160, (Model.step s a).1.regs.getLsbD 161, (Model.step s a).1.regs.getLsbD 162]) = _
    rw [stepBit _ _ 157 (by decide), stepBit _ _ 158 (by decide), stepBit _ _ 159 (by decide), stepBit _ _ 160 (by decide), stepBit _ _ 161 (by decide), stepBit _ _ 162 (by decide)]
    exact repack a._ptw_io_perf_9_value
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 61, (Model.step (Model.step s a).1 b).1.regs.getLsbD 62, (Model.step (Model.step s a).1 b).1.regs.getLsbD 63, (Model.step (Model.step s a).1 b).1.regs.getLsbD 64, (Model.step (Model.step s a).1 b).1.regs.getLsbD 65, (Model.step (Model.step s a).1 b).1.regs.getLsbD 66]) = _
    rw [stepBit _ _ 61 (by decide), stepBit _ _ 62 (by decide), stepBit _ _ 63 (by decide), stepBit _ _ 64 (by decide), stepBit _ _ 65 (by decide), stepBit _ _ 66 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 151, (Model.step s a).1.regs.getLsbD 152, (Model.step s a).1.regs.getLsbD 153, (Model.step s a).1.regs.getLsbD 154, (Model.step s a).1.regs.getLsbD 155, (Model.step s a).1.regs.getLsbD 156]) = _
    rw [stepBit _ _ 151 (by decide), stepBit _ _ 152 (by decide), stepBit _ _ 153 (by decide), stepBit _ _ 154 (by decide), stepBit _ _ 155 (by decide), stepBit _ _ 156 (by decide)]
    exact repack a._ptw_io_perf_10_value
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 67, (Model.step (Model.step s a).1 b).1.regs.getLsbD 68, (Model.step (Model.step s a).1 b).1.regs.getLsbD 69, (Model.step (Model.step s a).1 b).1.regs.getLsbD 70, (Model.step (Model.step s a).1 b).1.regs.getLsbD 71, (Model.step (Model.step s a).1 b).1.regs.getLsbD 72]) = _
    rw [stepBit _ _ 67 (by decide), stepBit _ _ 68 (by decide), stepBit _ _ 69 (by decide), stepBit _ _ 70 (by decide), stepBit _ _ 71 (by decide), stepBit _ _ 72 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 145, (Model.step s a).1.regs.getLsbD 146, (Model.step s a).1.regs.getLsbD 147, (Model.step s a).1.regs.getLsbD 148, (Model.step s a).1.regs.getLsbD 149, (Model.step s a).1.regs.getLsbD 150]) = _
    rw [stepBit _ _ 145 (by decide), stepBit _ _ 146 (by decide), stepBit _ _ 147 (by decide), stepBit _ _ 148 (by decide), stepBit _ _ 149 (by decide), stepBit _ _ 150 (by decide)]
    exact repack a._ptw_io_perf_11_value
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 73, (Model.step (Model.step s a).1 b).1.regs.getLsbD 74, (Model.step (Model.step s a).1 b).1.regs.getLsbD 75, (Model.step (Model.step s a).1 b).1.regs.getLsbD 76, (Model.step (Model.step s a).1 b).1.regs.getLsbD 77, (Model.step (Model.step s a).1 b).1.regs.getLsbD 78]) = _
    rw [stepBit _ _ 73 (by decide), stepBit _ _ 74 (by decide), stepBit _ _ 75 (by decide), stepBit _ _ 76 (by decide), stepBit _ _ 77 (by decide), stepBit _ _ 78 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 139, (Model.step s a).1.regs.getLsbD 140, (Model.step s a).1.regs.getLsbD 141, (Model.step s a).1.regs.getLsbD 142, (Model.step s a).1.regs.getLsbD 143, (Model.step s a).1.regs.getLsbD 144]) = _
    rw [stepBit _ _ 139 (by decide), stepBit _ _ 140 (by decide), stepBit _ _ 141 (by decide), stepBit _ _ 142 (by decide), stepBit _ _ 143 (by decide), stepBit _ _ 144 (by decide)]
    exact repack a._ptw_io_perf_12_value
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 79, (Model.step (Model.step s a).1 b).1.regs.getLsbD 80, (Model.step (Model.step s a).1 b).1.regs.getLsbD 81, (Model.step (Model.step s a).1 b).1.regs.getLsbD 82, (Model.step (Model.step s a).1 b).1.regs.getLsbD 83, (Model.step (Model.step s a).1 b).1.regs.getLsbD 84]) = _
    rw [stepBit _ _ 79 (by decide), stepBit _ _ 80 (by decide), stepBit _ _ 81 (by decide), stepBit _ _ 82 (by decide), stepBit _ _ 83 (by decide), stepBit _ _ 84 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 133, (Model.step s a).1.regs.getLsbD 134, (Model.step s a).1.regs.getLsbD 135, (Model.step s a).1.regs.getLsbD 136, (Model.step s a).1.regs.getLsbD 137, (Model.step s a).1.regs.getLsbD 138]) = _
    rw [stepBit _ _ 133 (by decide), stepBit _ _ 134 (by decide), stepBit _ _ 135 (by decide), stepBit _ _ 136 (by decide), stepBit _ _ 137 (by decide), stepBit _ _ 138 (by decide)]
    exact repack a._ptw_io_perf_13_value
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 85, (Model.step (Model.step s a).1 b).1.regs.getLsbD 86, (Model.step (Model.step s a).1 b).1.regs.getLsbD 87, (Model.step (Model.step s a).1 b).1.regs.getLsbD 88, (Model.step (Model.step s a).1 b).1.regs.getLsbD 89, (Model.step (Model.step s a).1 b).1.regs.getLsbD 90]) = _
    rw [stepBit _ _ 85 (by decide), stepBit _ _ 86 (by decide), stepBit _ _ 87 (by decide), stepBit _ _ 88 (by decide), stepBit _ _ 89 (by decide), stepBit _ _ 90 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 127, (Model.step s a).1.regs.getLsbD 128, (Model.step s a).1.regs.getLsbD 129, (Model.step s a).1.regs.getLsbD 130, (Model.step s a).1.regs.getLsbD 131, (Model.step s a).1.regs.getLsbD 132]) = _
    rw [stepBit _ _ 127 (by decide), stepBit _ _ 128 (by decide), stepBit _ _ 129 (by decide), stepBit _ _ 130 (by decide), stepBit _ _ 131 (by decide), stepBit _ _ 132 (by decide)]
    exact repack a._ptw_io_perf_14_value
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 91, (Model.step (Model.step s a).1 b).1.regs.getLsbD 92, (Model.step (Model.step s a).1 b).1.regs.getLsbD 93, (Model.step (Model.step s a).1 b).1.regs.getLsbD 94, (Model.step (Model.step s a).1 b).1.regs.getLsbD 95, (Model.step (Model.step s a).1 b).1.regs.getLsbD 96]) = _
    rw [stepBit _ _ 91 (by decide), stepBit _ _ 92 (by decide), stepBit _ _ 93 (by decide), stepBit _ _ 94 (by decide), stepBit _ _ 95 (by decide), stepBit _ _ 96 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 121, (Model.step s a).1.regs.getLsbD 122, (Model.step s a).1.regs.getLsbD 123, (Model.step s a).1.regs.getLsbD 124, (Model.step s a).1.regs.getLsbD 125, (Model.step s a).1.regs.getLsbD 126]) = _
    rw [stepBit _ _ 121 (by decide), stepBit _ _ 122 (by decide), stepBit _ _ 123 (by decide), stepBit _ _ 124 (by decide), stepBit _ _ 125 (by decide), stepBit _ _ 126 (by decide)]
    exact repack a._ptw_io_perf_15_value
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 97, (Model.step (Model.step s a).1 b).1.regs.getLsbD 98, (Model.step (Model.step s a).1 b).1.regs.getLsbD 99, (Model.step (Model.step s a).1 b).1.regs.getLsbD 100, (Model.step (Model.step s a).1 b).1.regs.getLsbD 101, (Model.step (Model.step s a).1 b).1.regs.getLsbD 102]) = _
    rw [stepBit _ _ 97 (by decide), stepBit _ _ 98 (by decide), stepBit _ _ 99 (by decide), stepBit _ _ 100 (by decide), stepBit _ _ 101 (by decide), stepBit _ _ 102 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 120, (Model.step s a).1.regs.getLsbD 115, (Model.step s a).1.regs.getLsbD 116, (Model.step s a).1.regs.getLsbD 117, (Model.step s a).1.regs.getLsbD 118, (Model.step s a).1.regs.getLsbD 119]) = _
    rw [stepBit _ _ 120 (by decide), stepBit _ _ 115 (by decide), stepBit _ _ 116 (by decide), stepBit _ _ 117 (by decide), stepBit _ _ 118 (by decide), stepBit _ _ 119 (by decide)]
    exact repack a._ptw_io_perf_16_value
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 103, (Model.step (Model.step s a).1 b).1.regs.getLsbD 104, (Model.step (Model.step s a).1 b).1.regs.getLsbD 105, (Model.step (Model.step s a).1 b).1.regs.getLsbD 106, (Model.step (Model.step s a).1 b).1.regs.getLsbD 107, (Model.step (Model.step s a).1 b).1.regs.getLsbD 108]) = _
    rw [stepBit _ _ 103 (by decide), stepBit _ _ 104 (by decide), stepBit _ _ 105 (by decide), stepBit _ _ 106 (by decide), stepBit _ _ 107 (by decide), stepBit _ _ 108 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 224, (Model.step s a).1.regs.getLsbD 225, (Model.step s a).1.regs.getLsbD 226, (Model.step s a).1.regs.getLsbD 227, (Model.step s a).1.regs.getLsbD 228, (Model.step s a).1.regs.getLsbD 229]) = _
    rw [stepBit _ _ 224 (by decide), stepBit _ _ 225 (by decide), stepBit _ _ 226 (by decide), stepBit _ _ 227 (by decide), stepBit _ _ 228 (by decide), stepBit _ _ 229 (by decide)]
    exact repack a._ptw_io_perf_17_value
  · change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 109, (Model.step (Model.step s a).1 b).1.regs.getLsbD 110, (Model.step (Model.step s a).1 b).1.regs.getLsbD 111, (Model.step (Model.step s a).1 b).1.regs.getLsbD 112, (Model.step (Model.step s a).1 b).1.regs.getLsbD 113, (Model.step (Model.step s a).1 b).1.regs.getLsbD 114]) = _
    rw [stepBit _ _ 109 (by decide), stepBit _ _ 110 (by decide), stepBit _ _ 111 (by decide), stepBit _ _ 112 (by decide), stepBit _ _ 113 (by decide), stepBit _ _ 114 (by decide)]
    change BitVec.ofNat 6 (RTL2Lean.pack [(Model.step s a).1.regs.getLsbD 218, (Model.step s a).1.regs.getLsbD 219, (Model.step s a).1.regs.getLsbD 220, (Model.step s a).1.regs.getLsbD 221, (Model.step s a).1.regs.getLsbD 222, (Model.step s a).1.regs.getLsbD 223]) = _
    rw [stepBit _ _ 218 (by decide), stepBit _ _ 219 (by decide), stepBit _ _ 220 (by decide), stepBit _ _ 221 (by decide), stepBit _ _ 222 (by decide), stepBit _ _ 223 (by decide)]
    exact repack a._ptw_io_perf_18_value
end RTL2LeanProofs
