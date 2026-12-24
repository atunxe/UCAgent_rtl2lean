# UCAgent_rtl2lean

**rtl2lean-ut 1.5.2** 用于按原始规格复验 RTL 模块与 Lean 证据，输出中文结论和离线 HTML。工作流适配 Linux x86_64 原生 rtl2lean `0.1.0+g36174997237a` 和 Lean 4.36.0。原生环境需单独安装并授权。

[技能目录](skills/rtl2lean-ut/) · [更新说明](skills/rtl2lean-ut/references/CHANGELOG.md) · [本机装配与 OpenCode](skills/README.md) · [中文工作流指南](skills/rtl2lean-ut/references/WORKFLOW_ZH.md)

## 快速验证

在 Linux 或 WSL 的仓库根目录运行。默认安装位置为 `~/rtl2lean-20261224-3617499`，其他位置请先将 `RTL2LEAN_NATIVE_ROOT` 设为原生安装目录的绝对路径。

```bash
wf="$PWD/skills/rtl2lean-ut/scripts/rtl2lean-locked"
bash "$wf" --version
bash "$wf" --check
bash "$wf" demo
```

[掩码示例](skills/rtl2lean-ut/assets/mask/) 对同一条 Lean 证明做两次审计。整模返回 `ready_for_review`，仍需人工复核。切片返回 `incomplete`，表示局部证明不足以验收整模。两份 HTML 位于终端打印目录下的 `audit/report/` 和 `sliced/report/`。

## 从 1.5.0 或 1.5.1 升级

保留历史锁、原始输入和原生环境。在上述终端进入旧项目，确认 `spec.lock.json` 是待迁移的规格锁后运行以下命令。

```bash
run=$(mktemp -d)
bash "$wf" migrate-spec --lock spec.lock.json --out "$run/rebuilt" --verify
```

查看 `$run/rebuilt/migration.json`、`audit/module_result.json` 和 `audit/report/report_final.html`。复验遇到已确认反例会返回 1，审计失败返回 2，存在范围缺口等未完成项返回 3。迁移完成不代表通过签核。只有单批模型锁时参见[单批迁移](skills/rtl2lean-ut/references/WORKFLOW_ZH.md#迁移已有工程)。

## 工作流

| 命令 | 用途 |
| --- | --- |
| `clock-preflight` | 展开原始 RTL，检查时钟域、极性与锁存器 |
| `lock-model` / `verify-locked` | 锁定并复验单批模型、计划和 Lean 证据 |
| `lock-spec` / `verify-spec` | 按原规格 CK 汇总批次、反例、范围缺口和仿真冲突 |
| `migrate-model` / `migrate-spec` | 在新目录重建旧模型或模块，再按需复验 |
| `register-bridge` | 生成寄存器映射引理并使用 Lean 检查 |
| `check-trace` | 复核特定格式的 L2TLB 事务记录 |
| `report-html` | 从已保存的模块审计生成离线 HTML |

可用 `bash "$wf" report-html 审计目录` 重新导出历史报告，或直接运行 `python3 skills/rtl2lean-ut/scripts/report_html.py 审计目录`。证明率分母含 assert、live 和 custom，分子只计 proven。覆盖与假设单列，验收还需核对原始 CK 和签核状态。报告可能包含源码和信号数据，分享前请检查内容。

## MMU 源码复核后剩余的断言

[按组件查看](examples/README.md) · [55 条 open](examples/open.csv) · [28 条反例](examples/counterexamples.csv) · [83 条合并表](examples/assertions.csv) · [复查方法](examples/source_check/README.md)

复核 21 个组件后，15 个组件仍有待查断言。28 条反例中，21 条在对应候选版复现，其余 7 条保留同源或发布版证据。候选修改尚未完成整模 Lean 签核。

## MMU 原锁复验归档

2026 年 12 月 22 日使用工作流 1.5.0 和原生 `4b138ea` 复验了 21 个组件。61 个批次的 284 条断言与自定义命题中，182 条已证、47 条反例、55 条未决。另有 131 条覆盖和 7 条假设。21 个组件均未完成整模签核。

归档目录已从当前分支移除。可在历史提交 `bd2cde6` 中查看[断言与证明](https://github.com/atunxe/UCAgent_rtl2lean/tree/bd2cde68a9af59dc7cd4068b0a97d668cab5a940/mmu-assertions)和[证明归档](https://github.com/atunxe/UCAgent_rtl2lean/tree/bd2cde68a9af59dc7cd4068b0a97d668cab5a940/mmu-proof.rtl2lean)。1.5.2 的专项回归结果单列在[更新说明](skills/rtl2lean-ut/references/CHANGELOG.md#验证记录)中。
