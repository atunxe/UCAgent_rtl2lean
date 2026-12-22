# TlbStorageWrapper 原规格场景核验

clock 上升沿驱动，reset 异步高有效，同步释放；用 Model.step 推进后在下一沿前读响应。完整模型自由初态中选零作可达场景，输入未列位为零；不是任意初态或任意历史安全性。无 ready，无公平性要求。另以原 RTL 交叉验证。

<FG-API>

<FC-INPUT-CONTRACT>

- <CK-API-INPUT> 沿上输入稳定、已知，CSR 跨响应稳定，hv/hg 互斥。单命中和内部路号须单独核对，不能假设为输入。

<FG-CORE>

<FC-LOOKUP>

- <CK-LOOKUP-HIT> 普通页同键命中、异键未命中。
- <CK-RESP-PAYLOAD> 普通页 PPN、权限、PBMT、类别。

<FC-CORE>

- <CK-REFILL-WRITE> 填充紧接有效读。
- <CK-REPLACE-PLRU> 连续两写同路，间隔一空拍两写异路，以旧键回读观察；另对照 48 叶参考树。
- <CK-COVER-BOUNDARY> 同拍写覆盖旧路与读屏蔽，次拍新键可见。

<FG-RECOVERY>

<FC-RECOVERY>

- <CK-SFENCE> 普通页 ASID 选择。
- <CK-HFENCE> hv/hg 全清类别匹配，保留普通项。

<FC-RESET>

- <CK-RESET> 复位后首读未命中，空闲保持另记。
