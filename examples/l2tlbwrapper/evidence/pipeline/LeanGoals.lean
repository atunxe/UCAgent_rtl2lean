import Verification
namespace RTL2LeanGoals
/-- [FG-CORE/FC-BEHAVIOR/CK-PERF-PIPE] All channels preserve the input from two rising edges ago. -/
def goal_perf : Prop := ∀ (s : Model.State) (a b c : Model.Inputs),
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_0_value = a._ptw_io_perf_0_value ∧
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_1_value = a._ptw_io_perf_1_value ∧
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_2_value = a._ptw_io_perf_2_value ∧
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_3_value = a._ptw_io_perf_3_value ∧
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_4_value = a._ptw_io_perf_4_value ∧
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_5_value = a._ptw_io_perf_5_value ∧
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_6_value = a._ptw_io_perf_6_value ∧
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_7_value = a._ptw_io_perf_7_value ∧
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_8_value = a._ptw_io_perf_8_value ∧
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_9_value = a._ptw_io_perf_9_value ∧
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_10_value = a._ptw_io_perf_10_value ∧
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_11_value = a._ptw_io_perf_11_value ∧
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_12_value = a._ptw_io_perf_12_value ∧
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_13_value = a._ptw_io_perf_13_value ∧
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_14_value = a._ptw_io_perf_14_value ∧
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_15_value = a._ptw_io_perf_15_value ∧
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_16_value = a._ptw_io_perf_16_value ∧
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_17_value = a._ptw_io_perf_17_value ∧
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_perf_18_value = a._ptw_io_perf_18_value
/-- [FG-CORE/FC-MEMORY/CK-WFI-SAFE] Safe reflects the request and absence of outstanding responses one sample later. -/
def goal_safe : Prop := ∀ (s : Model.State) (a b c : Model.Inputs),
  (Model.step (Model.step (Model.step s a).1 b).1 c).2.outputs.io_wfi_wfiSafe = if a.io_wfi_wfiReq = 1 ∧ b.waiting_resp_0 = 0 ∧ b.waiting_resp_1 = 0 ∧ b.waiting_resp_2 = 0 ∧ b.waiting_resp_3 = 0 ∧ b.waiting_resp_4 = 0 ∧ b.waiting_resp_5 = 0 ∧ b.waiting_resp_6 = 0 ∧ b.waiting_resp_7 = 0 ∧ b.waiting_resp_8 = 0 ∧ b.waiting_resp_9 = 0 ∧ b.waiting_resp_10 = 0 ∧ b.waiting_resp_11 = 0 ∧ b.waiting_resp_12 = 0 ∧ b.waiting_resp_13 = 0 ∧ b.waiting_resp_14 = 0 ∧ b.waiting_resp_15 = 0 then 1 else 0
end RTL2LeanGoals
