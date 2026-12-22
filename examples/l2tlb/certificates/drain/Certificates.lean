import Verification

set_option maxRecDepth 8192
set_option maxHeartbeats 0

theorem certified_p1_goal_fresh :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «stale» := BitVec.ofNat _ 0x0, «refill_helper_3» := BitVec.ofNat _ 0x1, «hptw_bypassed» := BitVec.ofNat _ 0x0, «flush» := BitVec.ofNat _ 0x0, «auto_out_d_bits_source» := BitVec.ofNat _ 0x6 }] }
     trace.verifies 1 0 .hit && trace.matches 0 "{\"trace\":[{\"outputs\":{\"write\":\"0x1\"},\"inputs\":{\"stale\":\"0x0\",\"refill_helper_3\":\"0x1\",\"hptw_bypassed\":\"0x0\",\"flush\":\"0x0\",\"auto_out_d_bits_source\":\"0x6\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":0}") = true := by
  native_decide

theorem certified_p2_goal_stale :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «stale» := BitVec.ofNat _ 0x40, «refill_helper_3» := BitVec.ofNat _ 0x1, «hptw_bypassed» := BitVec.ofNat _ 0x0, «flush» := BitVec.ofNat _ 0x0, «auto_out_d_bits_source» := BitVec.ofNat _ 0x6 }] }
     trace.verifies 2 0 .hit && trace.matches 0 "{\"trace\":[{\"outputs\":{\"write\":\"0x0\"},\"inputs\":{\"stale\":\"0x40\",\"refill_helper_3\":\"0x1\",\"hptw_bypassed\":\"0x0\",\"flush\":\"0x0\",\"auto_out_d_bits_source\":\"0x6\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":0}") = true := by
  native_decide
