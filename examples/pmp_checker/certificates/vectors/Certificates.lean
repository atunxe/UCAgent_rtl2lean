import Verification

set_option maxRecDepth 8192
set_option maxHeartbeats 0

theorem certified_p0_goal_strict0 :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «s» := BitVec.ofNat _ 0x0, «cmd» := BitVec.ofNat _ 0x0 }] }
     trace.verifies 0 0 .failed && trace.matches 0 "{\"trace\":[{\"outputs\":{},\"inputs\":{\"s\":\"0x0\",\"cmd\":\"0x0\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":0}") = true := by
  native_decide

theorem certified_p1_goal_strict1 :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «s» := BitVec.ofNat _ 0x1, «cmd» := BitVec.ofNat _ 0x0 }] }
     trace.verifies 1 0 .failed && trace.matches 0 "{\"trace\":[{\"outputs\":{},\"inputs\":{\"s\":\"0x1\",\"cmd\":\"0x0\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":0}") = true := by
  native_decide

theorem certified_p2_goal_window2 :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «s» := BitVec.ofNat _ 0x2, «cmd» := BitVec.ofNat _ 0x0 }] }
     trace.verifies 2 0 .hit && trace.matches 0 "{\"trace\":[{\"outputs\":{},\"inputs\":{\"s\":\"0x2\",\"cmd\":\"0x0\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":0}") = true := by
  native_decide

theorem certified_p3_goal_window3 :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «s» := BitVec.ofNat _ 0x3, «cmd» := BitVec.ofNat _ 0x0 }] }
     trace.verifies 3 0 .hit && trace.matches 0 "{\"trace\":[{\"outputs\":{},\"inputs\":{\"s\":\"0x3\",\"cmd\":\"0x0\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":0}") = true := by
  native_decide

theorem certified_p4_goal_window4 :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «s» := BitVec.ofNat _ 0x4, «cmd» := BitVec.ofNat _ 0x0 }] }
     trace.verifies 4 0 .hit && trace.matches 0 "{\"trace\":[{\"outputs\":{},\"inputs\":{\"s\":\"0x4\",\"cmd\":\"0x0\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":0}") = true := by
  native_decide

theorem certified_p5_goal_window5 :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «s» := BitVec.ofNat _ 0x5, «cmd» := BitVec.ofNat _ 0x0 }] }
     trace.verifies 5 0 .hit && trace.matches 0 "{\"trace\":[{\"outputs\":{},\"inputs\":{\"s\":\"0x5\",\"cmd\":\"0x0\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":0}") = true := by
  native_decide

theorem certified_p6_goal_priority :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «s» := BitVec.ofNat _ 0x6, «cmd» := BitVec.ofNat _ 0x7 }] }
     trace.verifies 6 0 .hit && trace.matches 0 "{\"trace\":[{\"outputs\":{},\"inputs\":{\"s\":\"0x6\",\"cmd\":\"0x7\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":0}") = true := by
  native_decide

theorem certified_p7_goal_edge7 :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «s» := BitVec.ofNat _ 0x7, «cmd» := BitVec.ofNat _ 0x4 }] }
     trace.verifies 7 0 .hit && trace.matches 0 "{\"trace\":[{\"outputs\":{},\"inputs\":{\"s\":\"0x7\",\"cmd\":\"0x4\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":0}") = true := by
  native_decide

theorem certified_p8_goal_edge8 :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «s» := BitVec.ofNat _ 0x8, «cmd» := BitVec.ofNat _ 0x5 }] }
     trace.verifies 8 0 .hit && trace.matches 0 "{\"trace\":[{\"outputs\":{},\"inputs\":{\"s\":\"0x8\",\"cmd\":\"0x5\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":0}") = true := by
  native_decide

theorem certified_p9_goal_edge9 :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «s» := BitVec.ofNat _ 0x9, «cmd» := BitVec.ofNat _ 0x1 }] }
     trace.verifies 9 0 .hit && trace.matches 0 "{\"trace\":[{\"outputs\":{},\"inputs\":{\"s\":\"0x9\",\"cmd\":\"0x1\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":0}") = true := by
  native_decide

theorem certified_p10_goal_edge10 :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «s» := BitVec.ofNat _ 0xa, «cmd» := BitVec.ofNat _ 0x2 }] }
     trace.verifies 10 0 .hit && trace.matches 0 "{\"trace\":[{\"outputs\":{},\"inputs\":{\"s\":\"0xa\",\"cmd\":\"0x2\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":0}") = true := by
  native_decide

theorem certified_p11_goal_edge11 :
    (let trace : Verification.Trace := { initial := BitVec.ofNat _ 0x0, inputs := [{ «s» := BitVec.ofNat _ 0xb, «cmd» := BitVec.ofNat _ 0x6 }] }
     trace.verifies 11 0 .hit && trace.matches 0 "{\"trace\":[{\"outputs\":{},\"inputs\":{\"s\":\"0xb\",\"cmd\":\"0x6\"}}],\"registers\":\"0x0\",\"initial\":\"0x0\",\"cycle\":0}") = true := by
  native_decide
