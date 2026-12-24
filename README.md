# UCAgent_rtl2lean

用于 RTL 模块验证的 **rtl2lean-workflow 1.5.0**。模块审计自动生成离线 HTML，支持直接导出历史结果。原生 rtl2lean 固定为 `0.1.0+4b138ea`，需另行安装。

## rtl2lean-ut 技能

[技能目录](skills/rtl2lean-ut/) · [本机安装与示例](skills/README.md) · [锁定验证指南](skills/rtl2lean-ut/references/WORKFLOW_ZH.md)

在 Linux 或 WSL 中，可直接运行 `bash skills/rtl2lean-ut/assets/mask/run.sh` 检查整模和切片的审计结果。需要完整技能时，使用安装脚本从本机已授权的 `4b138ea` 发行环境补齐原生脚本、模板和示例。已有同名技能将保留。

## MMU 源码复核后剩余的断言

[按组件查看](examples/README.md) · [55 条 open](examples/open.csv) · [28 条反例](examples/counterexamples.csv) · [83 条合并表](examples/assertions.csv) · [复查方法](examples/source_check/README.md)

复核 21 个组件后，15 个组件仍有待查断言。28 条反例中，21 条在对应候选版复现，其余 7 条保留同源或发布版证据。候选修改尚未完成整模 Lean 签核。

## MMU 原锁复验归档

[按组件查看断言与证明](mmu-assertions/README.md) · [证明归档](mmu-proof.rtl2lean/README.md) · [批次索引](mmu-proof.rtl2lean/bundle.json)

2026 年 12 月 22 日用工作流 1.5.0、原生 4b138ea 对 GPT 补测和既有项目的 21 个组件执行锁定复验。61 个批次中有 284 条断言与自定义命题，182 条已证、47 条反例、55 条未决。另有 131 条覆盖和 7 条假设。21 个组件均未完成整模签核。归档保留当时的原始结论。可用以下命令检查文件和复查单个批次。

```bash
(cd mmu-proof.rtl2lean && sha256sum --quiet -c SHA256SUMS)
(cd mmu-assertions && sha256sum --quiet -c SHA256SUMS)
python3 recheck_mmu.py bitmap monitor
```

## 快速验证

使用 Linux 或 WSL，在仓库根目录执行。启动器依赖 `~/rtl2lean-20261217-4b138ea/` 中的 `start.sh`、Python 虚拟环境和 `opencode-bin/rtl2lean`，以及配套的 Lean、Lake 和 Yosys。运行示例无需安装 OpenCode。

```bash
./workflow/rtl2lean-locked --version
bash examples/mask/run.sh
```

[示例电路](examples/mask/Example.sv) 的输出是两个输入的与。示例在临时目录中转换 RTL，用 [Lean 定理](examples/mask/proof.lean) 证明输出为高时输入 a 必须为高，再对照两种验收范围。两次使用相同的模型和证明。

| 范围 | 预期结果 | 含义 |
|---|---|---|
| full | `ready_for_review`，退出 0 | 完整模型已满足机械检查，仍需人工复核 |
| slice | `incomplete`，退出 3 | 局部证明通过，整模块仍有缺口 |

示例会检查两个退出结果。查看终端打印的临时目录下的 `audit/report/report_final.html` 和 `sliced/report/report_final.html`。

## 工作流

| 命令 | 用途 |
|---|---|
| `clock-preflight` | 展开原始 RTL，报告派生时钟、极性和锁存器 |
| `lock-model` / `verify-locked` | 锁定并复验单批模型、计划和 Lean 证据 |
| `lock-spec` / `verify-spec` | 按原始 CK 清单复验登记批次，汇总反例、未覆盖范围和仿真冲突 |
| `report-html` | 从已保存的模块审计重新生成离线 HTML，无须运行 Lean |
| `register-bridge` | 生成并校验寄存器映射引理 |
| `check-trace` | 复核 L2TLB 指定格式的握手、响应保持、回填与 flush 对照 |

模块验收以 `module_result.json` 和 `module_report_zh.md` 为准。单批 `verified` 仅表示该计划通过。时钟预检只诊断结构，不会重写 SRAM。仿真检查限定于提供的记录，不计入 Lean 证明数量。

完整流程、退出码和输入约定见 [中文使用指南](workflow/WORKFLOW_ZH.md)。可参考 [模块配置](examples/mask/module.json)、[原规格](examples/mask/spec.md) 和 [证据清单](examples/mask/evidence.json)。

## 安装与 OpenCode 接入

可直接使用仓库内的启动器。需要将工作流安装到当前用户的默认入口时执行以下命令。

```bash
bash workflow/install-locked.sh
~/.local/bin/rtl2lean-workflow --version
```

安装器保留历史版本，遇到同版本文件内容不同会停止，避免覆盖现有安装。已有本机版 1.4.0 的用户可直接运行仓库中的回归脚本。仓库版通过 `--specs` 指定 L2 规格目录。旧版 `example`、`doctor`、`verify` 和 `report` 命令另外依赖 `~/UCEnterprise-main/rtl2lean-ai/rtl2lean-workflow`。

OpenCode 更新脚本用于已有部署。它需要已有的 `rtl2lean-open-evidence` 和 `rtl2lean-ut` 技能、`rtl2lean-open` 命令及 `~/rtl2lean-open-evidence/opencode/` 部署源。脚本先备份配置，再更新已识别的说明。

```bash
python3 workflow/install-opencode.py
~/rtl2lean-20261217-4b138ea/start-opencode.sh
```

在新会话中输入以下请求。

```text
/rtl2lean-open 验证当前目录的模块。从原始规格与完整 RTL 文件清单开始，执行时钟预检、分批证明与原规格复验，保留反例和未覆盖项，输出中文报告。
```

## 测试

在固定工具链中运行单元测试。

```bash
(cd workflow && ~/rtl2lean-20261217-4b138ea/start.sh python -m unittest -v test_locked_workflow test_spec_audit test_report_html)
```

以下项目回归另需本地验证工程和相应的 RTL2Spec 数据。下列回归依赖原始项目的目录结构。已归档批次可用上面的独立复查脚本核对。L2 回归要求同时检出两个预期反例及相应仿真冲突。

```bash
bash workflow/regress-ptw.sh "$PWD/workflow/rtl2lean-locked"
bash workflow/regress-mmu.sh "$PWD/workflow/rtl2lean-locked"
# 将 spec_batch 设为包含 l2tlb 和 l2tlbwrapper 的 RTL2Spec 批次目录
out=$(mktemp -d)
python3 workflow/regress-l2.py "$out/results" --wf "$PWD/workflow/rtl2lean-locked" \
  --projects "$HOME/projects/rtl2lean-verify" --specs "${spec_batch:?请指定 RTL2Spec 批次目录}"
```

## 查看模块的离线 HTML 报告

`verify-spec --out DIR` 写出模块汇总后自动生成 `DIR/report/report_final.html`。报告独立于其他批次和运行，HTML 输出故障不会改变验证的退出码。已有 1.4.0 的模型及规格锁可直接复验，仍会检查所有输入和证据。若锁校验提前失败、没有模块汇总，则不会生成报告。

历史结果可直接导出。参数可以是含 `module/module_result.json` 的组件目录，也可以直接指向含 `module_result.json` 的审计输出目录。

```bash
rtl2lean-workflow report-html "$HOME/projects/rtl2lean-verify/dtlb_store/module"
```

默认写入审计目录内的 `report/report_final.html`，可用 `--out 路径.html` 另存。可直接在浏览器中打开，原文件链接依赖原目录结构。也可用 Python 3.10 以上版本执行 `python3 workflow/report_html.py 审计目录`。报告可能内嵌 Lean 源码和信号数据，分享前请检查内容。

证明率按最终批次的性质条数计算，分母包含 assert、live、custom，分子只计 proven。cover 和环境假设单列。请同时查看原规格 CK 和签核状态。缺少批次文件或计数不一致时，页面会提示核对并隐藏百分比。
