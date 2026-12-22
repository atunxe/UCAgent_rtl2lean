# PMP 原顶层验证计划

原清单，SYNTHESIS，clock 上升沿前观察，reset 高有效异步优先。输入逐拍任意二值，无 ready。事务 t 在 t+2 可见；排队期间复位取消。以复位表及上一笔待提交事务构造独立记分板。全称目标与具体序列检查分开；定向检查从具体初态复位并逐拍比较全部 480 端口。

<FG-API>

<FC-CSR-CONTRACT>

<CK-CSR-ACCEPT>

环境在采样沿提供已知稳定的 valid、addr、data；二值模型不检查物理建立保持时间。

<CK-CSR-CAPTURE>

全部 72 个目标连续写，按顺序延迟两拍，不丢不重排。

<CK-NO-EFFECT>

非法地址不影响配置，前一合法写仍须提交。

<FC-OUTPUT-MAP>

<CK-OUTPUT-MAP>

逐位检查所有 PMP L/A/X/W/R、PMA C/atomic/A/X/W/R 与双侧地址和掩码。

<FG-CORE>

<FC-PMP-CONFIG>

<CK-PMP-CFG>

四组独立逐字节更新，A=2 改为 3，W 要求 R，锁定保持。

<CK-PMP-ADDR>

32 项低 46 位更新，自锁及后继锁定 TOR 保护，末项无后继。

<CK-COVER-BOUNDARY>

全零、全一、首末条目、四种 A、W 无 R，锁前锁后，比较通过才计入。

<FC-PMA-CONFIG>

<CK-PMA-CFG>

四组按字节更新，含内部锁、C 与 atomic，A 和 W 同 PMP。

<CK-PMA-ADDR>

检查 32 项地址更新、截断、自锁和后继 TOR 保护。

<FG-MASK>

<FC-RANGE-MASK>

<CK-PMP-MASK>

许可地址写或未锁配置写且新 A 高位有效时刷新；按第 167 行公式，其他情况保持。

<CK-PMA-MASK>

同一公式核对两类触发，含默认地址、对齐及全一边界。

<FG-LOCK>

<FC-LOCK-IMMUTABILITY>

<CK-PMP-LOCK>

置锁后反复写配置、地址、前驱地址，保持至复位，覆盖两侧及跨组。

<FG-RECOVERY>

<FC-RESET-RECOVERY>

<CK-RESET>

按附录复位表检查复位中、释放首拍及取消待提交写；另核对沿间异步复位。
