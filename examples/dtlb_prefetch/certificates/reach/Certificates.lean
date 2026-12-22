import Verification

set_option maxRecDepth 8192
set_option maxHeartbeats 0

theorem certified_p0_goal_wait_req :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «reset» := BitVec.ofNat _ 0x1, «choice» := BitVec.ofNat _ 0x1 }, { «reset» := BitVec.ofNat _ 0x1, «choice» := BitVec.ofNat _ 0x1 }, { «reset» := BitVec.ofNat _ 0x1, «choice» := BitVec.ofNat _ 0x1 }, { «reset» := BitVec.ofNat _ 0x0, «choice» := BitVec.ofNat _ 0x1 }, { «reset» := BitVec.ofNat _ 0x0, «choice» := BitVec.ofNat _ 0x1 }, { «reset» := BitVec.ofNat _ 0x0, «choice» := BitVec.ofNat _ 0x1 }] }
     trace.verifies 0 5 .hit && trace.matches 5 "{\"trace\":[{\"outputs\":{},\"inputs\":{\"reset\":\"0x1\",\"choice\":\"0x1\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x1\",\"choice\":\"0x1\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x1\",\"choice\":\"0x1\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x0\",\"choice\":\"0x1\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x0\",\"choice\":\"0x1\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x0\",\"choice\":\"0x1\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":5}") = true := by
  native_decide

theorem certified_p1_goal_config0 :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «reset» := BitVec.ofNat _ 0x1, «choice» := BitVec.ofNat _ 0x0 }, { «reset» := BitVec.ofNat _ 0x1, «choice» := BitVec.ofNat _ 0x0 }, { «reset» := BitVec.ofNat _ 0x1, «choice» := BitVec.ofNat _ 0x0 }, { «reset» := BitVec.ofNat _ 0x0, «choice» := BitVec.ofNat _ 0x0 }, { «reset» := BitVec.ofNat _ 0x0, «choice» := BitVec.ofNat _ 0x0 }, { «reset» := BitVec.ofNat _ 0x0, «choice» := BitVec.ofNat _ 0x0 }] }
     trace.verifies 1 5 .hit && trace.matches 5 "{\"trace\":[{\"outputs\":{},\"inputs\":{\"reset\":\"0x1\",\"choice\":\"0x0\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x1\",\"choice\":\"0x0\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x1\",\"choice\":\"0x0\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x0\",\"choice\":\"0x0\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x0\",\"choice\":\"0x0\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x0\",\"choice\":\"0x0\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":5}") = true := by
  native_decide

theorem certified_p2_goal_config1 :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «reset» := BitVec.ofNat _ 0x1, «choice» := BitVec.ofNat _ 0x1 }, { «reset» := BitVec.ofNat _ 0x1, «choice» := BitVec.ofNat _ 0x1 }, { «reset» := BitVec.ofNat _ 0x1, «choice» := BitVec.ofNat _ 0x1 }, { «reset» := BitVec.ofNat _ 0x0, «choice» := BitVec.ofNat _ 0x1 }, { «reset» := BitVec.ofNat _ 0x0, «choice» := BitVec.ofNat _ 0x1 }, { «reset» := BitVec.ofNat _ 0x0, «choice» := BitVec.ofNat _ 0x1 }] }
     trace.verifies 2 5 .hit && trace.matches 5 "{\"trace\":[{\"outputs\":{},\"inputs\":{\"reset\":\"0x1\",\"choice\":\"0x1\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x1\",\"choice\":\"0x1\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x1\",\"choice\":\"0x1\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x0\",\"choice\":\"0x1\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x0\",\"choice\":\"0x1\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x0\",\"choice\":\"0x1\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":5}") = true := by
  native_decide

theorem certified_p3_goal_config2 :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «reset» := BitVec.ofNat _ 0x1, «choice» := BitVec.ofNat _ 0x2 }, { «reset» := BitVec.ofNat _ 0x1, «choice» := BitVec.ofNat _ 0x2 }, { «reset» := BitVec.ofNat _ 0x1, «choice» := BitVec.ofNat _ 0x2 }, { «reset» := BitVec.ofNat _ 0x0, «choice» := BitVec.ofNat _ 0x2 }, { «reset» := BitVec.ofNat _ 0x0, «choice» := BitVec.ofNat _ 0x2 }, { «reset» := BitVec.ofNat _ 0x0, «choice» := BitVec.ofNat _ 0x2 }] }
     trace.verifies 3 5 .hit && trace.matches 5 "{\"trace\":[{\"outputs\":{},\"inputs\":{\"reset\":\"0x1\",\"choice\":\"0x2\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x1\",\"choice\":\"0x2\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x1\",\"choice\":\"0x2\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x0\",\"choice\":\"0x2\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x0\",\"choice\":\"0x2\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x0\",\"choice\":\"0x2\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":5}") = true := by
  native_decide

theorem certified_p4_goal_config3 :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «reset» := BitVec.ofNat _ 0x1, «choice» := BitVec.ofNat _ 0x3 }, { «reset» := BitVec.ofNat _ 0x1, «choice» := BitVec.ofNat _ 0x3 }, { «reset» := BitVec.ofNat _ 0x1, «choice» := BitVec.ofNat _ 0x3 }, { «reset» := BitVec.ofNat _ 0x0, «choice» := BitVec.ofNat _ 0x3 }, { «reset» := BitVec.ofNat _ 0x0, «choice» := BitVec.ofNat _ 0x3 }, { «reset» := BitVec.ofNat _ 0x0, «choice» := BitVec.ofNat _ 0x3 }] }
     trace.verifies 4 5 .hit && trace.matches 5 "{\"trace\":[{\"outputs\":{},\"inputs\":{\"reset\":\"0x1\",\"choice\":\"0x3\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x1\",\"choice\":\"0x3\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x1\",\"choice\":\"0x3\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x0\",\"choice\":\"0x3\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x0\",\"choice\":\"0x3\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x0\",\"choice\":\"0x3\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":5}") = true := by
  native_decide

theorem certified_p5_goal_config4 :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «reset» := BitVec.ofNat _ 0x1, «choice» := BitVec.ofNat _ 0x4 }, { «reset» := BitVec.ofNat _ 0x1, «choice» := BitVec.ofNat _ 0x4 }, { «reset» := BitVec.ofNat _ 0x1, «choice» := BitVec.ofNat _ 0x4 }, { «reset» := BitVec.ofNat _ 0x0, «choice» := BitVec.ofNat _ 0x4 }, { «reset» := BitVec.ofNat _ 0x0, «choice» := BitVec.ofNat _ 0x4 }, { «reset» := BitVec.ofNat _ 0x0, «choice» := BitVec.ofNat _ 0x4 }] }
     trace.verifies 5 5 .hit && trace.matches 5 "{\"trace\":[{\"outputs\":{},\"inputs\":{\"reset\":\"0x1\",\"choice\":\"0x4\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x1\",\"choice\":\"0x4\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x1\",\"choice\":\"0x4\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x0\",\"choice\":\"0x4\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x0\",\"choice\":\"0x4\"}},{\"outputs\":{},\"inputs\":{\"reset\":\"0x0\",\"choice\":\"0x4\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":5}") = true := by
  native_decide
