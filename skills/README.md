# rtl2lean-ut · 工作流 1.5.2

[技能入口](rtl2lean-ut/SKILL.md) · [中文指南](rtl2lean-ut/references/WORKFLOW_ZH.md) · [更新说明](rtl2lean-ut/references/CHANGELOG.md) · [OPEN 排查](rtl2lean-ut/references/handling-open.md)

用原始规格和 RTL 文件清单建立检查点，按批次复验 Lean 证据，生成中文模块报告与离线 HTML。支持在新目录中迁移 1.5.0 和 1.5.1 的旧锁。

## 运行条件

在 Linux x86_64 或相应的 WSL 环境中使用。请先单独安装并授权原生 rtl2lean `0.1.0+g36174997237a`，使用 Python 3.12、Lean 4.36.0、Lake 和 Yosys。仿真回放还需 Picker、pytest 和 Verilator。

启动器默认使用 `~/rtl2lean-20261224-3617499`。其他位置请在运行、装配及启动客户端前设置 `RTL2LEAN_NATIVE_ROOT` 为绝对路径。该目录需包含 `start.sh`、`.venv/bin/python`、`.venv/bin/rtl2lean`、`opencode-bin/rtl2lean` 与 `packages/rtl2lean-release.json`。安装器读取本机已授权的环境，不下载原生包或复制授权文件。

## 从仓库直接试跑

在仓库根目录运行以下命令。

```bash
export SKILL="$PWD/skills/rtl2lean-ut"
wf="$SKILL/scripts/rtl2lean-locked"
bash "$wf" --version
bash "$wf" --check
bash "$wf" demo
```

[示例电路](rtl2lean-ut/assets/mask/Example.sv) 计算 `y = a & b`。[Lean 定理](rtl2lean-ut/assets/mask/proof.lean) 证明输出为高时输入 `a` 必须为高。脚本打印临时目录，使用同一份证明执行两次审计，检查以下结果后返回 0。

| 范围 | 审计状态 | 临时目录下的报告 |
| --- | --- | --- |
| 整模 `full` | `ready_for_review`，可进入人工复核 | `audit/report/report_final.html` |
| 切片 `slice` | `incomplete`，审计退出 3 | `sliced/report/report_final.html` |

## 装配完整技能并保留旧版

仓库含工作流实现。装配脚本从本机补齐原生参考文档、`ut.py`、`checkpoints.py`、`proof_repair.py`、`final_report.py`、报告模板、递增器、FIFO 和握手示例。安装到独立目录可与现有技能并存，目标已存在时脚本会停止。

```bash
parent="$HOME/.local/share/rtl2lean-skills/1.5.2"
python3 skills/rtl2lean-ut/scripts/install.py "$parent"
export RTL2LEAN_SKILL_DIR="$parent/rtl2lean-ut"
bash "$RTL2LEAN_SKILL_DIR/scripts/rtl2lean-locked" demo
```

装配后的 `rtl2lean-ut/` 仅供本机使用。若 OpenCode 的默认技能目录中还没有同名目录，也可将 `parent` 设为 `"$HOME/.config/opencode/skills"`。其他客户端可改为各自的技能目录。

## 接入 OpenCode

可选的[命令模板](rtl2lean-ut/assets/rtl2lean-open-152.md)通过 `RTL2LEAN_SKILL_DIR` 选择技能，未设置时使用 `~/.config/opencode/skills/rtl2lean-ut`。选择独立目录时，在启动客户端的终端中保留该环境变量。以下命令保留已有的同名命令，已有版本请先比较内容。

```bash
mkdir -p "$HOME/.config/opencode/commands"
cp -n skills/rtl2lean-ut/assets/rtl2lean-open-152.md "$HOME/.config/opencode/commands/"
export RTL2LEAN_SKILL_DIR="$HOME/.local/share/rtl2lean-skills/1.5.2/rtl2lean-ut"
```

进入项目目录后从该终端启动新的 OpenCode 会话。可以分别尝试下面的请求。

```text
/rtl2lean-open-152 demo
/rtl2lean-open-152 将当前目录的 spec.lock.json 迁移到新目录并复验，比较旧版结论，保留反例。
/rtl2lean-open-152 从原始规格和 RTL 文件清单验证当前模块，列出缺口，给出中文结论和 HTML 路径。
```

## 开发与测试

在仓库根目录下运行。单元测试使用原生环境中的 Python。L2 专项回归另需本地工程及 RTL2Spec 数据，参数见[中文指南](rtl2lean-ut/references/WORKFLOW_ZH.md#mmu-事务对照)。

```bash
native="${RTL2LEAN_NATIVE_ROOT:-$HOME/rtl2lean-20261224-3617499}"
(cd skills/rtl2lean-ut/scripts && "$native/start.sh" python -m unittest discover -s tests -v)
```

`example`、`doctor`、`verify` 和 `report` 兼容入口另需独立安装的 `~/.local/bin/rtl2lean-workflow-1.5.2`，可用 `RTL2LEAN_LEGACY_WORKFLOW` 指定同版本可执行文件。其余命令和示例可从技能目录直接运行。分享报告前请检查其中的源码、路径及信号数据。
