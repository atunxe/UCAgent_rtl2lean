> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Slice verification map

Plan `@PROJECTS@/rtl2lean-verify/llptw/config/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/llptw/config/model`
Timebase `global_timestep`
Lean exit `0` · Verification exit `0`

Mapped **2/2** · Goal checkpoints resolved **2/2** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CONFIG/FC-CONFIG/CK-BITMAP-CFG` | 7 | resolved | `p0_goal_entry` (assert) · proven · `@PROJECTS@/rtl2lean-verify/llptw/config/checks/check_slice.sv:11`<br>Slot zero normal memory return cannot enter bitmap when disabled. |
| `FG-CONFIG/FC-CONFIG/CK-CSR` | 11 | resolved | `p1_goal_stage` (assert) · proven · `@PROJECTS@/rtl2lean-verify/llptw/config/checks/check_slice.sv:13`<br>Two-stage return takes last walk unless a page fault occurred. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_goal_entry.lean` | Universal combinational slice check: goal_entry | `p0_goal_entry` | compiled | `RTL2LeanProofs.p0_goal_entry` · accepted |
| `proof_goal_stage.lean` | Universal combinational slice check: goal_stage | `p1_goal_stage` | compiled | `RTL2LeanProofs.p1_goal_stage` · accepted |
