> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# top_access verification map

Plan `@PROJECTS@/rtl2lean-verify/dtlb_load/access/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/dtlb_load/access/model`
Timebase `global_timestep`
Lean exit `0` · Verification exit `0`

Mapped **1/1** · Goal checkpoints resolved **1/1** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-LOAD/FC-PERM/CK-EXCP` | 8 | resolved | `p0_goal_exclusive` (assert) · proven · `@PROJECTS@/rtl2lean-verify/dtlb_load/access/checks/top.sv:48`<br>At most one fault class is reported across all command types.<br>`p1_goal_bare` (assert) · proven · `@PROJECTS@/rtl2lean-verify/dtlb_load/access/checks/top.sv:50`<br>Disabled translation suppresses all permission faults. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `Bridge.lean` | Shared state or combinational projection | `helper` | compiled | — |
| `p0_goal_exclusive.lean` | Prove Model.p0_goal_exclusive_safe | `p0_goal_exclusive` | compiled | `RTL2LeanProofs.p0_goal_exclusive` · accepted |
| `p1_goal_bare.lean` | Prove Model.p1_goal_bare_safe | `p1_goal_bare` | compiled | `RTL2LeanProofs.p1_goal_bare` · accepted |

## Diagnostics

- `lean_warning` unused variable `n34`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-verify/dtlb_load/access/checks/Bridge.lean`
- `lean_warning` unused variable `n35`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-verify/dtlb_load/access/checks/Bridge.lean`
- `lean_warning` unused variable `n15`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-verify/dtlb_load/access/checks/Bridge.lean`
- `lean_warning` unused variable `n32`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-verify/dtlb_load/access/checks/Bridge.lean`
- `lean_warning` unused variable `n33`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-verify/dtlb_load/access/checks/Bridge.lean`
