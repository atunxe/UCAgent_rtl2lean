# L2TlbPrefetch（原文 §形式化属性契约、P-HISTORY、P-FLUSH）
单 clock 上升沿，reset 高有效异步；全输入、任意 185 位状态，一步关系可逐拍使用。无 ready 公平性。SYNTHESIS 去除不可综合的 initial，另回放原配置。
<FG-L2PF>
输入契约与边界见 monitor/plan_functions.md。
<FC-BEHAVIOR>
<CK-CANDIDATE>
有效输入下一拍 VPN 为 38 位加 8 后向下对齐，空闲保持。
<CK-DEDUP>
以沿前四槽有效组判重；命中不新置，未命中可置，背压保持 valid。
<CK-OUTPUT-HANDSHAKE>
非取消消费写旧候选组并轮转，检查四槽及未选槽；另复核背压改写。
<CK-S2XLATE>
两位独立实时使能。
<FC-RECOVERY>
<CK-FLUSH>
任一源清有效位；另查消费同拍指针不动和禁止物理写入。
<CK-RESET>
异步 settle 输出与历史无效，指针归零。
