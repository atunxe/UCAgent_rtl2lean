> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Control verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlbwrapper/attempt-507i_34n/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlbwrapper/attempt-507i_34n/build/control`
Timebase `rising_edge`
Lean exit `1` · Verification exit `1`

Mapped **3/3** · Goal checkpoints resolved **2/3** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-BEHAVIOR/CK-REQ-PRIORITY` | 9 | resolved | `p0_goal_priority` (assert) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlbwrapper/attempt-507i_34n/checks/control.sv:17`<br>Port zero excludes port one.<br>`p1_goal_both` (cover) · covered at cycle 0 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlbwrapper/attempt-507i_34n/checks/control.sv:19`<br>Both ports compete. |
| `FG-CORE/FC-MEMORY/CK-MEM-ALIGN` | 15 | resolved | `p2_goal_align` (assert) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlbwrapper/attempt-507i_34n/checks/control.sv:21`<br>Issued line starts on a 64 byte boundary. |
| `FG-CORE/FC-MEMORY/CK-MEM-GATE` | 19 | counterexample | `p3_goal_gate` (assert) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlbwrapper/attempt-507i_34n/checks/control.sv:23`<br>Neither cancellation window permits a valid A.<br>`p4_goal_hold` (assert) · counterexample at cycle 19 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlbwrapper/attempt-507i_34n/checks/control.sv:25`<br>Pending offer must persist with identical payload.<br>`p5_goal_resume` (cover) · covered at cycle 20 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlbwrapper/attempt-507i_34n/checks/control.sv:27`<br>WFI withdrawal followed by renewed offer matching gated bus. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_priority.lean` | 排他性 | `p0_goal_priority` | compiled | `RTL2LeanProofs.p0_goal_priority` · accepted |
| `proof_both.lean` | 双有效竞争 | `p1_goal_both` | compiled | `RTL2LeanProofs.p1_goal_both_witness` · accepted |
| `proof_align.lean` | 64B 对齐 | `p2_goal_align` | compiled | `RTL2LeanProofs.p2_goal_align` · accepted |
| `proof_gate.lean` | 控制窗口禁止发出 | `p3_goal_gate` | compiled | `RTL2LeanProofs.p3_goal_gate` · accepted |
| `proof_hold.lean` | WFI 背压反例 | `p4_goal_hold` | compiled | `RTL2LeanProofs.p4_goal_hold_counterexample` · accepted |
| `proof_resume.lean` | WFI 解除后恢复 | `p5_goal_resume` | compiled | `RTL2LeanProofs.p5_goal_resume_witness` · accepted |
