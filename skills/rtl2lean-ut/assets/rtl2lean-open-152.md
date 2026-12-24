---
description: 用 rtl2lean-workflow 1.5.2 验证 RTL、迁移旧锁、复验并生成中文 HTML
---

使用 rtl2lean-ut 1.5.2。若设置了 RTL2LEAN_SKILL_DIR，读取该目录中的 SKILL.md。否则读取 ~/.config/opencode/skills/rtl2lean-ut/SKILL.md。执行该目录的 scripts/rtl2lean-locked --version 和 --check，核对工作流 1.5.2、原生 3617499 和 Lean 4.36.0。版本不匹配时说明所选目录和实际版本，停止此次验证。按照同一目录中的 references/WORKFLOW_ZH.md 执行，全程使用该启动器。

用户要求 smoke 或 demo 时运行 demo 并核对两份报告。遇到旧规格锁优先执行 migrate-spec --verify，单批旧锁配合原证据清单执行 migrate-model。迁移使用全新目录，保留历史锁、输入和反例。已有 1.5.2 锁使用 verify-spec 或 verify-locked。

新模块从原始规格和完整 RTL 清单开始。确认时钟和复位，分批建模、锁定并复验。先处理反例回放，再处理 OPEN。缺少原始规格时明确范围缺口。用中文分别报告证明、覆盖、反例、未决、仿真、假设和签核状态。给出本次 module_result.json 和 report/report_final.html 的绝对路径，未生成时说明中断原因。

用户请求

$ARGUMENTS
