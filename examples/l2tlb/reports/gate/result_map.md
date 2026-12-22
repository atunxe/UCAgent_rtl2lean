> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Gate verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlb/attempt-k0mkmsol/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlb/attempt-k0mkmsol/build/gate2`
Timebase `rising_edge`
Lean exit `1` · Verification exit `1`

Mapped **2/2** · Goal checkpoints resolved **1/2** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-MEMORY/CK-MEM-REQ-FORMAT` | 9 | counterexample | `p0_goal_format` (assert) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlb/attempt-k0mkmsol/checks/check_gate.sv:52`<br>Valid reads are aligned and retain the selected source.<br>`p1_goal_hold` (assert) · counterexample at cycle 3 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlb/attempt-k0mkmsol/checks/check_gate.sv:54`<br>Backpressured requests stay valid with unchanged payload.<br>`p2_goal_resume` (cover) · covered at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlb/attempt-k0mkmsol/checks/check_gate.sv:56`<br>A request resumes following WFI withdrawal. |
| `FG-RECOVERY/FC-FLUSH/CK-WFI-SAFE` | 17 | resolved | `p3_goal_safe` (assert) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlb/attempt-k0mkmsol/checks/check_gate.sv:58`<br>Block new reads after WFI and signal safety after drain.<br>`p4_goal_idle` (cover) · covered at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlb/attempt-k0mkmsol/checks/check_gate.sv:60`<br>Empty pipeline reaches WFI safety. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_format.lean` | Alignment and ID projection | `p0_goal_format` | compiled | `RTL2LeanProofs.p0_goal_format` · accepted |
| `support_frames.lean` | Reset, idle, PTW stall, WFI, resume | `helper` | compiled | — |
| `proof_hold.lean` | Strict stall failure | `p1_goal_hold` | compiled | `RTL2LeanProofs.p1_goal_hold_counterexample` · accepted |
| `proof_resume.lean` | Reissue after withdrawal | `p2_goal_resume` | compiled | `RTL2LeanProofs.p2_goal_resume_witness` · accepted |
| `proof_idle.lean` | Safe after empty WFI | `p4_goal_idle` | compiled | `RTL2LeanProofs.p4_goal_idle_witness` · accepted |
| `proof_safe.lean` | Two history implications by induction | `p3_goal_safe` | compiled | `RTL2LeanProofs.p3_goal_safe` · accepted |
