# rtl2lean-ut · 工作流 1.5.0

[技能入口](rtl2lean-ut/SKILL.md) · [中文工作流指南](rtl2lean-ut/references/WORKFLOW_ZH.md) · [OPEN 排查](rtl2lean-ut/references/handling-open.md)

用原始规格和 RTL 文件清单建立检查点，按批次复验 Lean 证据，最终输出中文模块报告和离线 HTML。工作流随技能目录提供，可在 Linux 或 WSL 中使用。原生 rtl2lean 版本固定为 `0.1.0+4b138ea`，需要单独安装并授权。

## 运行示例

在仓库根目录执行以下命令。默认使用 `~/rtl2lean-20261217-4b138ea`。如果原生环境位于其他位置，运行前将 `RTL2LEAN_NATIVE_ROOT` 设为对应的绝对路径。该目录需含 `start.sh`、`.venv/bin/python`、`opencode-bin/rtl2lean` 和 `packages/rtl2lean-release.json`，并能运行 Lean、Lake 和 Yosys。

```bash
export SKILL="$PWD/skills/rtl2lean-ut"
bash "$SKILL/scripts/rtl2lean-locked" --version
bash "$SKILL/assets/mask/run.sh"
```

[示例电路](rtl2lean-ut/assets/mask/Example.sv) 计算 `y = a & b`。[Lean 定理](rtl2lean-ut/assets/mask/proof.lean) 证明输出为高时输入 `a` 必须为高。脚本在临时目录中用同一份证明执行两次审计，并检查以下结果。

| 审计范围 | 预期状态 | 临时目录下的报告 |
| --- | --- | --- |
| 整模 `full` | `ready_for_review`，可进入人工复核 | `audit/report/report_final.html` |
| 切片 `slice` | `incomplete`，整模范围仍有缺口 | `sliced/report/report_final.html` |

## 在本机装配完整技能

仓库中的 [rtl2lean-ut/](rtl2lean-ut/) 已含锁定验证和报告脚本。要使用原生辅助脚本、参考资料、模板和更多示例，执行以下命令。安装器读取本机原生发行环境，核对版本后在指定父目录内创建 `rtl2lean-ut/`。它不会下载软件或复制授权文件。

```bash
# 从仓库根目录安装到 OpenCode 的用户级技能目录
python3 skills/rtl2lean-ut/scripts/install.py "$HOME/.config/opencode/skills"
```

如果目标已存在，安装器会停止并保留原目录。可以先装配到临时目录，再对照新旧内容。其他客户端也可将参数换成其技能目录。请将装配后的副本留在本机。

```bash
out=$(mktemp -d)
python3 skills/rtl2lean-ut/scripts/install.py "$out"
bash "$out/rtl2lean-ut/assets/mask/run.sh"
```

重启客户端后，可以在待验证项目中这样发起请求。

> 使用 rtl2lean-ut 验证当前模块。从原始规格和 RTL 文件清单开始，执行时钟预检、分批证明与规格复验。保留反例，列出未覆盖的检查点，给出中文报告和 HTML 路径。

## 文件与依赖

| 目录 | 用途 |
| --- | --- |
| [agents/](rtl2lean-ut/agents/) | 技能名称和默认提示 |
| [assets/](rtl2lean-ut/assets/) | 掩码示例。装配后还有报告模板、两位递增器、FIFO 与握手示例 |
| [references/](rtl2lean-ut/references/) | 工作流和未决目标排查。装配后可从 `native-ut.md` 查看原生用法 |
| [scripts/](rtl2lean-ut/scripts/) | 1.5.0 启动器、锁定验证、规格审计、HTML 导出和本机装配工具 |

仿真回放还需 Picker、pytest 和 Verilator。L2 专项回归需要相应的工程数据。旧命令 `example`、`doctor`、`verify` 和 `report` 依赖独立的旧版工作流。公开报告前，请检查其中的源代码、路径及信号数据。
