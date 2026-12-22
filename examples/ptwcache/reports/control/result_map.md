> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Control verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwcache/attempt-scf9a9m5/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwcache/attempt-scf9a9m5/build/bound`
Timebase `rising_edge`
Lean exit `1` · Verification exit `1`

Mapped **7/7** · Goal checkpoints resolved **4/7** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-INPUT-CONTRACT/CK-API-REQ` | 9 | counterexample | `p2_goal_overlap` (assert) · counterexample at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwcache/attempt-scf9a9m5/checks/top_bound.sv:229`<br>Strict exclusion of concurrent response and admission. |
| `FG-API/FC-INPUT-CONTRACT/CK-API-REFILL` | 13 | resolved | `p1_goal_block` (assert) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwcache/attempt-scf9a9m5/checks/top_bound.sv:227`<br>Refill blocks acceptance. |
| `FG-API/FC-INPUT-CONTRACT/CK-API-BITMAP` | 17 | resolved | `p0_goal_conflict` (assert) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwcache/attempt-scf9a9m5/checks/top_bound.sv:225`<br>Conflict rejects both transactions. |
| `FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY` | 25 | resolved | `p8_goal_full` (cover) · covered at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwcache/attempt-scf9a9m5/checks/top_bound.sv:241`<br>Full pipeline backpressure.<br>`p9_goal_empty` (cover) · covered at cycle 1 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwcache/attempt-scf9a9m5/checks/top_bound.sv:243`<br>Empty pipeline blocked by refill.<br>`p10_goal_wait` (cover) · covered at cycle 1 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwcache/attempt-scf9a9m5/checks/top_bound.sv:245`<br>Concurrent wakeup and refill waiting. |
| `FG-RECOVERY/FC-RECOVERY/CK-FLUSH-EFFECT` | 33 | counterexample | `p4_goal_cancel` (assert) · counterexample at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwcache/attempt-scf9a9m5/checks/top_bound.sv:233`<br>No response on fence.<br>`p5_goal_admit` (assert) · counterexample at cycle 1 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwcache/attempt-scf9a9m5/checks/top_bound.sv:235`<br>No admission on fence.<br>`p6_goal_clear` (assert) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwcache/attempt-scf9a9m5/checks/top_bound.sv:237`<br>No residual response after fence. |
| `FG-RECOVERY/FC-RECOVERY/CK-RESET-RECOVERY` | 37 | resolved | `p3_goal_reset` (assert) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwcache/attempt-scf9a9m5/checks/top_bound.sv:231`<br>Reset and release are quiet. |
| `FG-OBSERVE/FC-OBSERVE/CK-PERF-COUNT` | 45 | counterexample | `p7_goal_count` (assert) · counterexample at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwcache/attempt-scf9a9m5/checks/top_bound.sv:239`<br>Ingress stall total after two edges. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_conflict.lean` | 冲突拍双阻塞 | `p0_goal_conflict` | compiled | `RTL2LeanProofs.p0_goal_conflict` · accepted |
| `proof_block.lean` | 回填禁止请求握手 | `p1_goal_block` | compiled | `RTL2LeanProofs.p1_goal_block` · accepted |
| `support_history.lean` | 打包位投影与复位/冲刷历史归纳 | `helper` | compiled | — |
| `proof_clear.lean` | 冲刷次拍无响应 | `p6_goal_clear` | compiled | `RTL2LeanProofs.p6_goal_clear` · accepted |
| `proof_reset.lean` | 复位与释放首拍无响应 | `p3_goal_reset` | compiled | `RTL2LeanProofs.p3_goal_reset` · accepted |
| `proof_overlap.lean` | 新旧事务重叠 | `p2_goal_overlap` | compiled | `RTL2LeanProofs.p2_goal_overlap_counterexample` · accepted |
| `proof_cancel.lean` | 冲刷同拍旧响应 | `p4_goal_cancel` | compiled | `RTL2LeanProofs.p4_goal_cancel_counterexample` · accepted |
| `proof_admit.lean` | 冲刷同拍入口握手 | `p5_goal_admit` | compiled | `RTL2LeanProofs.p5_goal_admit_counterexample` · accepted |
| `proof_count.lean` | 累计值与事件脉冲分离 | `p7_goal_count` | compiled | `RTL2LeanProofs.p7_goal_count_counterexample` · accepted |
| `proof_full.lean` | 满流水等待 | `p8_goal_full` | compiled | `RTL2LeanProofs.p8_goal_full_witness` · accepted |
| `proof_empty.lean` | 空流水回填等待 | `p9_goal_empty` | compiled | `RTL2LeanProofs.p9_goal_empty_witness` · accepted |
| `proof_wait.lean` | 唤醒冲突等待 | `p10_goal_wait` | compiled | `RTL2LeanProofs.p10_goal_wait_witness` · accepted |
