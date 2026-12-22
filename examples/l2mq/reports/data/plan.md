# L2TlbMissQueue 原规格核对计划

clock 上升沿前采样，高有效异步 reset 优先，五源同步刷新取消同拍保留效果。二值接口，不假定公平性或初始空队；空队载荷不采信。控制锥仅对队列控制和位置负责，数据义务另列缺口。

<FG-API>

<FC-INPUT-CONTRACT>

<CK-API-INPUT>

等待至握手期间入口 43 位载荷稳定；不限制输出和恢复源。

<FG-CORE>

<FC-BEHAVIOR>

<CK-ENQ-STORE>

接受 1..40 项，检查写位置与占用递推；每项保留且只消费一次，需另核实实际存储。

<CK-FIFO-ORDER>

混合流按队头依次消费，读位置只随消费回绕递增；数据同序仍须逐笔比对。

<FC-PAYLOAD>

<CK-EGRESS-PAYLOAD>

有效出口 38/2/2/1 位匹配入队，HptwReq 和 hptwId 为零，含全边界组合。

<FC-CAPACITY>

<CK-BOUNDARY>

从复位开始，空读、填满、满等待、同拍入出、读写回绕并排空。

<FG-RECOVERY>

<FC-RECOVERY>

<CK-FLUSH>

任意五源与握手组合，清空并从零重新开始，不消费旧数据。

<CK-RESET>

复位清空、可接受、首项位置零且数据正确。
