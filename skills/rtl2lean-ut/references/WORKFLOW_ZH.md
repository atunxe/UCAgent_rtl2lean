# rtl2lean-workflow 1.5.2 使用说明

## 选择工具链

在 Linux 或 WSL 的 Bash 中，将 `SKILL` 设为包含 [SKILL.md](../SKILL.md) 的绝对目录。从仓库根目录开始时可用以下命令。进入待验证项目后，继续使用同一终端里的 `wf` 变量。

```bash
export SKILL="$PWD/skills/rtl2lean-ut"
wf="$SKILL/scripts/rtl2lean-locked"
# 通过网页上传或解压后，如果脚本缺少执行权限，可在自己的副本中执行下一行
test -x "$wf" || chmod +x "$wf"
"$wf" --version
"$wf" --check
```

工作流版本为 `1.5.2`，配套原生版本为 `0.1.0+g36174997237a`。启动器默认查找 `~/rtl2lean-20261224-3617499`。如另有安装位置，先将 `RTL2LEAN_NATIVE_ROOT` 设为对应的绝对路径。该目录应包含可执行的 `start.sh`、`.venv/bin/python`、`opencode-bin/rtl2lean` 和原始发布元数据 `packages/rtl2lean-release.json`。原生包和命令行需来自同一个 Python 3.12 虚拟环境。仅支持 Linux x86_64 构建。启动时核对发行元数据、扩展和留存的 wheel。模型锁同时核对工具文件、模型声明和实际运行的 Lean 4.36.0。

可先运行 `"$wf" demo` 检查工具链。示例把配置和输入复制到临时目录，验证同一条 Lean 证明在整模及切片下的审计结论。整模应为 `ready_for_review`，切片应为 `incomplete`。两次输出均含 HTML 报告。

在已加载 `rtl2lean-ut` 的会话中，可以这样提出请求。

```text
使用 rtl2lean-ut 验证当前目录的模块 <top>。从原始规格和 RTL 文件清单开始，执行锁定验证。对反例先回放，对 OPEN 继续补证，输出中文报告和未覆盖范围。
```

已有项目可明确指定模型、计划和证据清单。新项目需能找到真实 RTL、依赖文件、top、时钟复位及规格。若只提供 RTL2Spec 目录，先检查目录内的 inputs、filelist 和设计文档，缺失依赖时再定位源码仓。不要猜测缺失的环境协议。

## 迁移已有工程

从 1.5.0 的 `4b138ea` 或 1.5.1 的 `de21997` 切换时，请先阅读[更新说明](CHANGELOG.md)。保留原工程、旧锁和配套工具。旧锁使用绝对路径，原始 RTL、include、计划、旧模型、证据与已登记的仿真数据须能按原路径读取。每次选择不存在的输出目录，放在所有旧模型之外。

在同一个终端进入旧项目。优先按规格锁迁移整个模块。以下命令假设规格锁名为 `spec.lock.json`。

```bash
run=$(mktemp -d)
"$wf" migrate-spec --lock spec.lock.json --out "$run/module" --verify
```

先读 `$run/module/migration.json`，再查看 `$run/module/audit/module_result.json` 和 `$run/module/audit/report/report_final.html`。命令会重建各批模型，保留原始 CK、批次范围、映射、阻断项与仿真配置。省略 `--verify` 只生成新锁，之后可用下面的命令另行复验。

```bash
"$wf" verify-spec --lock "$run/module/spec.lock.json" --out "$run/recheck"
```

只有单批模型锁时，按实际文件名选择原证据清单。省略 `--inventory` 只重建模型。单批锁不冻结清单和证明源文件，须另行确认它们对应待复验的版本。

```bash
run=$(mktemp -d)
"$wf" migrate-model --lock config_model.lock.json \
  --inventory config_evidence.json --out "$run/batch"
```

目标目录含 `model/`、`model.lock.json`、`conversion.json` 和 `migration.json`。复验时再读 `results/workflow_result.json` 与 `results/result_map.md`。新版自动读取模型的 `LeanGoals.lean`。旧清单中无目标归属且与模型声明摘要相同的同名文件只核对一次声明来源，实际证明文件仍需逐项登记。

若迁移报错，先检查原文件摘要、转换日志与 IR 差异。新版允许附加 `word_ir`，旧 IR 字段必须一致。失败目录可保留排查，重试时换新目录。新锁仍会引用原输入，不能删除旧工程。回退时使用原版本启动器、原生环境和原锁。仅需浏览旧审计时直接运行 `python3 "$SKILL/scripts/report_html.py" 审计目录`，无需重建或启动原生工具。

## 模块请求的必经检查

1. 从原始设计文档的 CK 表和完整 filelist.f 建立范围。检查文档其他章节、测试计划、接口方向、时钟、复位、宏和所有历史反例。不要从已证目标反推规格。纯 RTL 或不兼容的表格可以先做局部验证，在最终报告注明原规格尚未核对。
2. 有主时钟时，转换前先在原始顶层运行以下命令，按工程修改参数。输入为每行一个文件的平面清单，相对路径以清单目录为准。复杂清单应按原编译配置导出等价清单，保留源文件顺序。-D SYNTHESIS 仅在原工程要求时使用。

```bash
wf="$SKILL/scripts/rtl2lean-locked"
run=$(mktemp -d "$PWD/run.XXXXXXXX")
"$wf" clock-preflight --filelist inputs/Example/filelist.f --top Example --clock clock -D SYNTHESIS --out "$run/clocks"
```

检查 clocks.json 中的时钟别名、驱动、极性、负载与锁存器。退出 3 表示存在需复核的结构，0 仅表示未发现这类障碍。不得直连门控时钟、固定 X、静默删去 SRAM 或修改历史锁。原生整模转换失败时记录原始报错，可继续使用 cone 或 slice 证明局部义务。转换仍用原生工具，结构检查不会自动重写电路或证明等价。

3. 每批按下节生成模型锁和证据清单。属性本身的 description 必须有完整的 [FG-TOP/FC-ARB/CK-HOLD] 这类标签，仅在证据清单的 purpose 中填写无法建立映射。检查 result_map.md 的独立性提示。简单赋值与断言的词法相似度只用于发现复写风险，漏报和误报均可能发生。对照独立的事务历史、输入输出关系、复位与取消、正反例。确认环境项约束的是输入。对于输出保持即使原文标为 Assume 也要用 dut 并单独证明。遇到门控与保持冲突，分别报告严格契约、门控时的实际撤销及恢复，不自动豁免。
4. 按下面示例建立 module.json，路径相对配置文件。spec 是原始 Markdown 文件，属性表前三列须为 CK 标识、Assert/Assume/Cover/Seq/Live、要求。其他位置出现却未在表中列出的 CK 会阻止锁定。owners 中未指定的 Assume 默认待审，其余默认 dut。blockers 登记跨批已知冲突，未裁定前不得删除。使用所有有效批次，旧反例移出清单前须有独立处置记录。工具无法自动发现漏登记的批次或判断自然语言与形式化语义是否等价。

```json
{
  "top": "Example",
  "clock": "clock",
  "defines": ["SYNTHESIS"],
  "spec": "outputs/Example_design_document_zh.md",
  "filelist": "inputs/Example/filelist.f",
  "owners": {"CK-INPUT": "environment", "CK-RESP": "dut"},
  "blockers": {"CK-RESP": "复核背压时是否允许撤销"},
  "batches": [
    {"name": "arb", "scope": "slice", "lock": "arb/config_model.lock.json",
     "inventory": "arb/config_evidence.json",
     "map": {"FG-TOP/FC-ARB/CK-HOLD": "CK-RESP"}}
  ]
}
```

map 以本批完整 FG/FC/CK 路径为键，同名 CK 默认直接对应。slice 是切片，cone 是保留部分输出的逻辑锥。full 仅用于原顶层、原文件顺序、原时钟和宏、同名 CK 的完整模型。附加测试壳、改写时序和切点不能标为 full。每模型合并为一份清单。缺少整模时继续保留局部证据。

```bash
"$wf" lock-spec --config module.json --lock "$run/spec.lock.json"
"$wf" verify-spec --lock "$run/spec.lock.json" --out "$run/module"
```

lock-spec 冻结规格、RTL、映射、模型锁、计划、Lean 文件及可选波形。变更后审查差异并另建新锁。verify-spec 在新目录重跑时钟检查（配置了 clock 时）、每批无缓存 Lean 验收和已登记仿真记录的复核。最终读 module_result.json 和 module_report_zh.md，缺少结果文件按未完成处理。2 表示审计或工具错误，1 表示至少一个已核验的批次反例，3 表示证据不全、模拟冲突、时钟障碍或仍需核对。0 只代表同一个完整模型已满足机械检查，可进入人工复核。任何退出码都不自动签核。局部 workflow_result.json 的 verified 仅适用于 local_plan。

## HTML 报告

每次 verify-spec 保存 module_result.json 后，会在同一输出目录内生成 `report/report_final.html`。包括反例、未完成和有汇总文件的审计错误。优先给出本次报告的绝对路径。若验证在写出汇总前停止，请说明错误，不要引用旧报告。单批 verify-locked 仍使用 result_map.md 和 diagnosis_zh.md。历史审计可独立导出，跨原生构建复验请先迁移旧锁。

用以下命令重新导出保存的模块审计，无须重跑 Lean。导出状态只表示报告数据是否可读取，验证结论以 module_result.json 为准。

```bash
"$wf" report-html "$run/module"
"$wf" report-html "$run/module" --out "$run/review.html"
```

报告按批次累加证明目标，分母为 assert、live、custom，分子为其中的 proven。反例、有界和未决保留在分母，覆盖见证与假设独立计数。没有证明目标时显示横线。核对原始 CK 缺口、未处置反例、时钟和仿真结果。禁止用局部 Proven 率推断整模通过。

反例表来自已记录的 Lean 见证，最多显示截至失败拍的 16 拍、24 个信号。未导出的内部信号需单独回放 RTL 核对。页面可内嵌已核对摘要的短 Lean 文件，外部原件链接需保留原目录结构。在 WSL 中将 HTML 输出到 Windows 盘时，指向 Linux 文件的链接会使用 `file://wsl.localhost/` 和对应发行版名称，浏览器需要允许访问本机文件。

## MMU 事务对照

check-trace 支持本项目 L2TLB monitor 的 ports.json 和逐拍 [t, inputs, outputs] JSONL 或 gzip，未列出的值为零。从第 0 拍连续采样，D 无 ready，限定不交织的 64 字节读、每笔两拍 256 位。按 A 握手、source、地址、flush 和数据记录事务，检查拼接、过期回填以及 A 和端口 0 响应的严格保持。source 7 及以上的特殊路径不计入正反对照。--require-pair 需要相同 source、地址和两拍数据的正常写入与过期丢弃。WFI 可阻止新请求，已发响应仍可排空。不要把此检查当作页表参考模型、全系统活性证明或通用总线检查器。

```bash
"$wf" check-trace --ports system/ports.json --require-pair --trace system/run03/normal0.jsonl.gz --trace system/run03/io_sfence_valid8.jsonl.gz --out "$run/trace"
```

在 module.json 可选添加 `"simulations": [{"profile":"l2tlb","ports":"system/ports.json","traces":["system/run03/normal0.jsonl.gz","system/run03/io_sfence_valid8.jsonl.gz"]}]`。Wrapper 可选 `{"profile":"wrapper_a","traces":["output/extended/v5/withdraw.log"]}`，只检查连续打印窗口的 A.valid 与地址，不推断完整事务身份。仿真退出 1 表示观测到冲突，3 表示未完成或缺少对照，均阻止进入复核。此回归需要额外的项目数据。将 `projects` 设置为含 l2tlb 和 l2tlbwrapper 验证工程的目录，将 `spec_batch` 设置为包含 l2tlb 和 l2tlbwrapper 的 RTL2Spec 批次目录。两项目回归脚本 `python3 "$SKILL/scripts/regress-l2.py" "$run/regression" --wf "$wf" --projects "$projects" --specs "$spec_batch"` 会先逐批迁移旧模型，再核对两个预期反例与相应仿真失败。只检查某个模块时可追加 `--top L2TLB` 或 `--top L2TLBWrapper`。

## 单批锁定与复验

使用[随包启动器](../scripts/rtl2lean-locked)。原生转换、检查和回放通过其 `native` 子命令进行。`verify` 是旧入口，局部 Lean 证据验收使用 `verify-locked`。不要在已有模型目录上重复转换。多任务使用独立模型、证据和输出目录。

```bash
wf="$SKILL/scripts/rtl2lean-locked"
"$wf" --version
# 仅在新模型上创建一次。同构建、同工具链的已有锁可以直接复验。
"$wf" lock-model --model build/formal/model --plan plan_functions.md --lock config_model.lock.json
run=$(mktemp -d "$PWD/run.XXXXXXXX")
"$wf" verify-locked --model build/formal/model --plan plan_functions.md \
  --lock config_model.lock.json --inventory config_evidence.json --out "$run/results"
```

按实际项目调整路径。直接复验要求模型、源代码、计划、工具和参数相符。新增或改动 LeanGoals.lean 也要审查并重新锁定。小模型省略 gate_modules 时无需改 manifest。保留旧锁和旧结果，发现漂移先解释差异。

## 每次排查的顺序

1. 确认转换和构建成功，核对实际属性数量、标签、clock、reset、宏与 include 路径。检查 SYNTHESIS 对断言可见性的影响。模型变化后重新核对每个目标 ID。
2. 查看 workflow_result.json 和 result_map.md。0 仅表示本次局部计划成功，1 有已核验反例，2 为输入、工具、编译或审计失败，3 为 OPEN、有界结果或检查点缺失。纯环境检查点单列为 environment，不计入目标分母，混合检查点保留所有原始目标状态。只含假设的项目不能通过。核对每个纯环境检查点符合原始计划，防止把 DUT 义务写成假设。
3. 有反例时先在原 RTL 上回放，核对首个失败拍、复位进入退出、无请求时的旧输出、采样沿、flush 延时及响应同拍和跨拍冲突。修补只在隔离副本中做，保留修前和修后同一用例并补触发覆盖。更晚返回的旧响应还要核对上下游协议。明确区分固定输入、简化模型和全输入结论。
4. 有完整验证结果时读 diagnosis_zh.md 和 diagnosis.json。若清单缺少登记，先核对同目录的候选清单和依赖，再做独立锁定复验。其他清单只读检查，不自动加载为证明。缺少覆盖用可达见证解决。编译和归属错误先修复，再考虑求解。
5. 干净的 OPEN 或仅有界的 RTL 安全断言会按需生成 probes 目录。默认总计 30 秒探测预算，`--probe-seconds 0` 关闭。支持 v1 单上升沿 IR 和已知门类型。每条性质按 enable 和 condition 切出依赖，保留未知初态为自由变量，不施加环境约束。comb 检查任意当前状态，base 检查初态，step 检查任意一步转移，induction 再加入前一拍原性质。不同帧使用独立输入。每个查询保留门索引、状态位、CNF、日志及可用的 LRAT 候选证书。
6. 按诊断选择 Lean 局部证明。宽载荷可按槽位或索引拆分，另证分支完备。状态上限可联合归纳监视器与 RTL 计数一致性，检查初态、保持和安全推论。若只在首拍后成立，另证初态安全及进入条件。不能把不变量添加为环境假设。SAT 可能来自不可达状态或违反环境的输入，UNSAT 只提供证明路线。须在 Lean 中验证实际模型、CNF 和证书的关联，并让原生工具接受原始安全定理。最后用完整证据清单复验，独立报告 RTL 回放、覆盖和假设。

## 寄存器映射

适用于带 evalWires 和 packed registers 的单上升沿模型。小型内联表达式模型可能没有该布局。下面的信号仅用于 PTWFilter 示例，其他模块用其 model.ir.json 中的真实 aliases。

```bash
"$wf" register-bridge --model build/formal/model --signal mon_outstanding \
  --signal inflight_counter --out "$run/bridge"
```

工具核对门连接、初始线序和寄存器打包顺序，按实际 pack 或 packChunks 生成 Lean 引理，从源文件重新构建后检查。register_map.json 的 lean_checked 表示映射引理检查成功，模块性质仍需独立证明。对于 `stateBits` 模型，优先检查 `nextBit_*_eq`，其余位核对 `baseRegs`。输出的 `projection` 字段分别为 `native` 或 `base`。
