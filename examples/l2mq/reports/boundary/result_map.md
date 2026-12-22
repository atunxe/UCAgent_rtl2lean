> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# control verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/build/control`
Timebase `rising_edge`
Lean exit `0` · Verification exit `3`

Mapped **2/7** · Goal checkpoints resolved **1/6** · Environment only **1** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-INPUT-CONTRACT/CK-API-INPUT` | 9 | environment | `p0_env_stable` (assume) · assumption · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/checks/top_control.sv:13`<br>Input data remains stable while waiting through acceptance. |
| `FG-CORE/FC-BEHAVIOR/CK-ENQ-STORE` | 17 | missing | — |
| `FG-CORE/FC-BEHAVIOR/CK-FIFO-ORDER` | 21 | missing | — |
| `FG-CORE/FC-PAYLOAD/CK-EGRESS-PAYLOAD` | 27 | missing | — |
| `FG-CORE/FC-CAPACITY/CK-BOUNDARY` | 33 | resolved | `p1_goal_roundtrip` (cover) · covered at cycle 84 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/checks/top_control.sv:24`<br>Empty attempt, forty writes, continued full stall, simultaneous transfer, both wraps and empty again. |
| `FG-RECOVERY/FC-RECOVERY/CK-FLUSH` | 41 | missing | — |
| `FG-RECOVERY/FC-RECOVERY/CK-RESET` | 45 | missing | — |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_roundtrip.lean` | 复位后填满、等待、同拍、回绕并排空 | `p1_goal_roundtrip` | compiled | `RTL2LeanProofs.p1_goal_roundtrip_witness` · accepted |

## Environment

- `p0_env_stable` (assume) · [FG-API/FC-INPUT-CONTRACT/CK-API-INPUT] Input data remains stable while waiting through acceptance. · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/checks/top_control.sv:13`
