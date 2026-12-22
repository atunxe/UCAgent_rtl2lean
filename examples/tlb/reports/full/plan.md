# TLB 顶层验证计划

按原文 §形式化属性契约、Testplan 和附录 D/E 验收。clock 上升沿前取样，reset 异步高有效，释放后预热两拍 CSR，响应只在前拍请求有效且未取消时使用。完整模型定向序列选取一个允许初态，不能代替任意历史安全性。切片在无状态组合输入上全称量化。

<FG-API>
<FC-INPUT-CONTRACT>
<CK-API-INPUT>
请求载荷与取消信号稳定到沿，外部协议待确认。
<CK-API-PTW>
环境可即时接收并提供匹配响应，待外部确认。不得约束 DUT 输出。

<FG-CORE>
<FC-LOOKUP>
<CK-LOOKUP-HIT>
48 路命中唯一、阶段、ASID/global、VMID、页级与有效索引对照；定向先空查、回填、改页与改索引。
<CK-PREFAULT>
比较规范边界与越界分类，下一拍预故障优先，禁止 miss 与非叶子。
<CK-RESP-STEER>
核对直通、翻译页号与偏移、miss、PBMT 和 GPA。
<CK-COVER-CONFIG>
请求接受时采集四阶段及 39/48 和 x4 交叉，对照输出阶段与请求。
<FC-FAULT>
<CK-FAULT>
按指令权限、特权、SUM/MXR、阶段和 A 位检查 AF/PF/GPF 和假、非叶 PTE。
<FC-PTW>
<CK-PTW-BYPASS>
响应后第一拍与后续存储命中比较；禁写对照检查旁路消失。
<CK-COVER-BOUNDARY>
连续未命中，延迟 1/2/多拍返回，flush 冲突及全有效存储。
<FC-REFILL>
<CK-REFILL-SFENCE>
多次回填、PLRU、宿主和虚拟化失效集合、CSR 变化与失效生效拍禁写及事后重查。
<CK-GPA>
两阶段 GPF 后取 GPA，核对匹配与低位拼接、非叶及饱和清除。
<FG-RECOVERY>
<FC-RECOVERY>
<CK-RECOVERY>
同拍取消不发 PTW，复位中断及首查为空，失效与回填隔离。
