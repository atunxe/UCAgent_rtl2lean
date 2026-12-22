# MMU 断言与证明结果

2026-12-22 锁定复验覆盖 21 个组件、61 个批次。**没有组件完成整模签核**。15 个组件返回 counterexample，5 个 incomplete。LLPTW 的时钟预检失败，整模返回 audit_error，另有 8 条局部反例。合计 16 个组件涉及反例。点击下表组件查看原规格要求、性质语句和 Lean 证据。

|性质类别|总数|已证|反例|未决|其他|
|---|---:|---:|---:|---:|---|
|RTL 断言 assert|144|54|47|43|—|
|Lean 命题 custom|140|128|0|12|—|
|覆盖 cover|131|—|—|1|130 条命中|
|环境假设 assume|7|—|—|—|7 条假设|

共 284 条断言及自定义命题，182 条已证，47 条有反例，55 条未决。已证比例为 64.08%。部分命题只检查指定输入或时间范围，证明率不能代表整模覆盖率。表中未决包含 1 条未命中的覆盖。

## 如何查证

- [284 条断言与命题](assertions.csv) · [47 条反例](counterexamples.csv) · [56 条未决](unresolved.csv) · [全部 422 条性质](properties.csv)
- [21 个组件](modules.csv) · [252 项原规格 CK](checkpoints.csv) · [完整 JSON](index.json) · [证据包](../mmu-proof.rtl2lean/README.md)
- 用 component、batch、id 联合定位性质。CSV 中的 evidence、result 和 spec 路径从证据包根目录开始。分号分隔一项对应的多条记录。CSV 对可能触发表格公式的开头加单引号，JSON 保留原文。
- 252 个 CK 中，35 项有反例、91 项冲突、72 项部分覆盖、40 项缺少证据、13 项属于环境、1 项待负责人复核。35 项中有 34 个规格 assert，另 1 个规格 assume 也关联了原生反例。批次间可能检查相同条件，47 条记录不能当作 47 个独立缺陷。
- LLPTW 的 TwoLevelRRArbiter 在 Yosys 初值处理阶段无法为 selLow 得到常量，详见[时钟预检日志](../mmu-proof.rtl2lean/reports/llptw/clock_check/yosys.txt)。审计错误与局部反例均保留。

## 按组件查询

|组件|原规格锁版本|1.5.0 整模结论|CK|反例 CK|已证|反例|未决|覆盖命中|假设|
|---|---|---|---:|---:|---:|---:|---:|---:|---:|
|[bitmap](bitmap.md)|1.5.0|counterexample|17|1|18|2|0|1|0|
|[bitmapcache](bitmapcache.md)|1.5.0|incomplete|10|0|8|0|0|0|0|
|[dtlb_load](dtlb_load.md)|1.4.0|incomplete|11|0|4|0|0|0|0|
|[dtlb_prefetch](dtlb_prefetch.md)|1.4.0|counterexample|14|1|4|1|0|6|0|
|[dtlb_store](dtlb_store.md)|1.4.0|counterexample|11|2|5|2|0|0|0|
|[hptw](hptw.md)|1.5.0|counterexample|13|2|15|2|0|3|0|
|[l2mq](l2mq.md)|1.5.0|incomplete|7|0|9|0|1|1|1|
|[l2pf](l2pf.md)|1.5.0|counterexample|8|1|10|2|0|4|0|
|[l2tlb](l2tlb.md)|1.5.0|counterexample|16|1|3|1|0|4|0|
|[l2tlbwrapper](l2tlbwrapper.md)|1.5.0|counterexample|18|2|5|2|0|3|0|
|[llptw](llptw.md)|1.4.0|audit_error|14|4|11|8|0|6|0|
|[pmp](pmp.md)|1.5.0|incomplete|13|0|18|0|11|1|0|
|[pmp_checker](pmp_checker.md)|1.4.0|counterexample|13|1|18|2|0|10|0|
|[ptw](ptw.md)|1.5.0|counterexample|13|3|3|6|21|31|2|
|[ptwcache](ptwcache.md)|1.5.0|counterexample|12|3|4|4|0|3|0|
|[ptwfilter](ptwfilter.md)|1.5.0|counterexample|16|4|2|5|20|16|1|
|[ptwfilter_entry](ptwfilter_entry.md)|1.4.0|counterexample|9|5|9|5|0|4|1|
|[ptwrepeater](ptwrepeater.md)|1.4.0|counterexample|10|3|7|3|0|29|2|
|[tlb](tlb.md)|1.5.0|counterexample|12|1|14|1|0|1|0|
|[tlbfa](tlbfa.md)|1.5.0|counterexample|6|1|3|1|3|7|0|
|[wrapper](wrapper.md)|1.4.0|incomplete|9|0|12|0|0|0|0|
