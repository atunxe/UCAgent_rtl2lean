> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Packed verification map

Plan `@PROJECTS@/rtl2lean-verify/pmp_checker/packed/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/pmp_checker/packed/model`
Timebase `global_timestep`
Lean exit `0` · Verification exit `0`

Mapped **1/1** · Goal checkpoints resolved **1/1** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-RECOVERY/FC-RECOVERY/CK-STATELESS` | 3 | resolved | `lean_goal_history` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/pmp_checker/packed/model/LeanGoals.lean:4`<br>Any two prior states yield identical outputs for the same current inputs. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | Define history independence on the packed DUT | `helper` | compiled | — |
| `proof_lean_goal_history.lean` | [FG-RECOVERY/FC-RECOVERY/CK-STATELESS] Any two prior states yield identical outputs for the same current inputs. | `lean_goal_history` | compiled | `RTL2LeanProofs.lean_goal_history` · accepted |
