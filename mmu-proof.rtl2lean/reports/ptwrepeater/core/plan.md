# PTWRepeaterNB
原规格 §形式化属性契约；clock 上升沿前取样，异步高复位，二值任意初态，不假设公平性。

<FG-CORE>

<FC-REQ-FORWARD>

<CK-REQ-ACCEPT>

入口接受后下一周期目标 valid 与载荷正确，接受后释放

<CK-REQ-BACKPRESSURE>

占用期间 ready 为 0 且 valid/载荷保持

<FC-RESP-FORWARD>

<CK-RESP-ACCEPT>

响应进入后下一周期 TLB valid 与全字段正确，消费后释放

<CK-RESP-BACKPRESSURE>

缓冲占用期间 ready 为 0 且载荷保持

<FG-RECOVERY>

<FC-RECOVERY>

<CK-FLUSH>

维护源有效后约 3 周期清除占用，已完成事务不回滚

<CK-FLUSH-RACE>

同拍竞争时清零优先于未完成保持，已握手事务保留

<CK-RESET>

复位立即 ready=1、valid=0，释放后恢复空闲
