# MMU 证明归档

本包采用按组件和批次分层的目录。同名 Lean 模块需要隔离，61 个模型分别存放。查看[断言与证明汇总](../mmu-assertions/README.md)或从 [bundle.json](bundle.json) 选择组件及批次。[toolchain.json](toolchain.json) 记录各批次的工具和版本。

## 数据来源与边界

- XiangShan DefaultConfig 单核生成 RTL，提交 e716c765824900ff78816b92ac827fd4aa2cab35。原始 RTL 已逐项与发布文件核对。随附[木兰宽松许可证第 2 版](sources/LICENSE-MulanPSL2.txt)。切片、监视器和受控输入的结论受各自计划约束。
- 采用 2026-12-21 GPT 补测与旧工程的最终规格锁。10 个组件由 openai/gpt-6.3-astra 补建，11 个沿用既有工程，旧工程的建模模型未统一追溯。8 份规格锁来自 1.4.0，13 份来自 1.5.0。2026-12-22 的复验统一使用 rtl2lean-workflow 1.5.0、原生 0.1.0+4b138ea、Lean 4.19.0，禁用证明缓存。未混入 DeepSeek、修复候选或重复的历史尝试。
- 每批独立检查。10 批 full、41 批 slice、10 批 cone。全模型上的有限场景也不等于全称证明。结果由整模报告的 module_signoff 和原始 CK 共同解释。

## 目录与校验

|位置|内容|
|---|---|
|sources/rtl、monitors、filelists|原始 RTL、监视器及派生切片、各批输入清单。分批清单从本目录解析，宏定义见 bundle.json|
|model/组件/批次|原始顶层、门级模块、Runtime.lean、Verification.lean、manifest.json、model.ir.json 及 Lake 配置。Model.lean 是导入原始顶层的便捷入口|
|evidence/组件/批次|按清单保留的证明、辅助文件及 LeanGoals.lean。只有提供自定义命题的 21 批含 LeanGoals.lean，其余批次的性质来自 RTL|
|certificates/组件/批次|原生 result_proof.json、证明文件指纹及输入锁。28 批含证书源码，按原生结果的 certificate_source 原样提取为 Certificates.lean，SHA-256 与 certificate_sha256 逐项一致|
|reports/组件|锁定规格、配置、规格锁、时钟检查、审计报告、各批计划及诊断|
|SHA256SUMS|包内所有文件的 SHA-256，清单自身除外|

在本目录运行 `sha256sum -c SHA256SUMS`。归档将本机工程前缀统一记为 `@PROJECTS@`。每个组件的 reports/组件/path_index.json 将原锁中的文件名映射到包内路径。原始锁和报告中的历史指纹保持不变，路径替换后的文件以 SHA256SUMS 为准。原锁是审计快照，不能把路径替换后的锁直接交给 verify-spec。

## 独立复查某个批次

在仓库根目录安装好 README 指定的原生工具后运行以下命令。脚本在临时目录恢复模型依赖，按清单调用 native prove，禁用缓存和搜索，核对退出码、性质 ID、种类、逐项状态和统计。该命令只复查选定的原生批次，完整规格审计另见 reports。

```bash
RTL2LEAN_BUILD=4b138ea python3 recheck_mmu.py bitmap monitor
```
