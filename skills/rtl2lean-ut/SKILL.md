---
name: rtl2lean-ut
description: 使用 rtl2lean-workflow 1.5.2 验证 RTL 模块，迁移 1.5.0 或 1.5.1 模型锁与规格锁，复验 FG/FC/CK 和 Lean 证据，排查 OPEN、回放反例并生成中文 HTML。
---

# RTL 模块验证

把 `SKILL` 设为本文件所在目录的绝对路径。在待验证项目中运行下列命令，确认工作流为 `1.5.2`、原生版本为 `0.1.0+g36174997237a`、Lean 为 `4.36.0`。可通过 `RTL2LEAN_NATIVE_ROOT` 指定已授权的 Linux x86_64 原生环境。检查失败时说明缺失项并保留旧环境。

```bash
wf() { bash "$SKILL/scripts/rtl2lean-locked" "$@"; }
wf --version
wf --check
```

先读[中文工作流指南](references/WORKFLOW_ZH.md)和[更新说明](references/CHANGELOG.md)。原生转换、检查、证明和回放用 `wf native`。需要编写计划、检查、Lean 证据或运行仿真时，查看本机装配后的 `references/native-ut.md`。缺少该文件时可通过 `wf --check` 定位本机原生技能，或在仓库里用 `scripts/install.py` 装配到新目录。

## 按输入选择工作流

- 用户要求演示或自检时执行 `wf demo`。同一条证明在[整模](assets/mask/module.json)应得到 `ready_for_review`，在切片应得到 `incomplete`。检查打印目录中的两份 HTML。
- 已有 1.5.0 或 1.5.1 规格锁时，优先运行 `wf migrate-spec --lock 旧规格锁 --out 新目录 --verify`。只有单批模型锁时运行 `wf migrate-model --lock 旧模型锁 --inventory 原证据清单 --out 新目录`。保留原始输入、锁与历史结果。对照 `migration.json` 和实际复验结果，逐项解释差异。仅重建成功时不沿用旧证明结论。
- 已有相同工具链的 1.5.2 锁时，用 `wf verify-spec` 或 `wf verify-locked` 在新目录复验。仅导出历史审计时使用 `wf report-html`，注明结果所属版本。

## 建立新模块的范围和证据

1. 从原始规格和完整 RTL 文件清单开始。记录顶层、文件顺序、宏、包含目录、时钟、复位、采样边沿和假设。只读使用 DUT 与历史结果。规格缺失时注明范围缺口，保留可复核的局部工作。
2. 单时钟转换前执行 `wf clock-preflight`。保留时钟门控和 X 语义。按原始配置运行 `wf native convert` 和 `wf native inspect`，核对属性数量、标签和实际输入输出。整模转换受阻时记录原始错误，标明后续切片或逻辑锥的范围。
3. 将原始 CK 与各批次的 FG/FC/CK 对应起来。逐项复核环境约束，特别注意标为 Assume 的 DUT 输出。为每个目标登记 Lean 证明或见证，按依赖顺序排列。为各批次分别建立输出目录。
4. 在新模型上执行 `wf lock-model`。用 `wf verify-locked` 复验计划与完整清单，检查 `workflow_result.json`、`result_map.md` 和 `diagnosis_zh.md`。锁定检查发现差异时，先解释产生差异的输入或工具变化。

## 处理未完成项并汇总

- 遇到反例，保留原证据，先核对首个失败拍、复位历史、有效条件、握手及相邻拍的输出。按相同输入和时序回放。修正监视器时保留新旧检查点的对应关系。
- 遇到 OPEN，按[未完成目标排查表](references/handling-open.md)区分构建失败、清单遗漏、覆盖不足与证明缺口。可用 `wf register-bridge` 核对打包状态。候选不变量须回到原模型证明并重新复验。求解器输出和有界搜索只作辅助证据。
- 用 `wf lock-spec` 冻结审查后的原规格、批次映射和证据，再用 `wf verify-spec` 生成模块审计。分别报告证明分子与分母、覆盖见证、环境假设、原始 CK 缺口、仿真、反例和签核状态。单批通过仅说明该批计划已满足。
- 读取本次 `module_result.json` 和 `module_report_zh.md`。即便退出码非零，也检查本次 `report/report_final.html`，如已生成则给出绝对路径。若无汇总文件，报告中断阶段。保留人工复核要求。
