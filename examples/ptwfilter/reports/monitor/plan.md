# PTWFilter 原规格附录 D
clock 上升沿前取样，高有效异步 reset；同步历史从复位开始，延迟链释放后等待两拍。任意输入，仅约束受阻入口保持；响应每拍一笔，无额外响应信用假设。

<FG-API>

<FC-INPUT-CONTRACT>
<CK-API-INPUT>
输入协议

<FC-CONFIG>
<CK-CFG-LIVE>
实时上下文

<FG-CORE>

<FC-ACCEPT>
<CK-ACCEPT-READY>
ready 关系
<CK-ENQ-PAYLOAD>
入队 payload
<CK-COVER-BOUNDARY>
容量边界

<FC-FILTER>
<CK-DUP-FILTER>
过滤正确
<CK-COVER-FILTER>
过滤分箱

<FC-ISSUE>
<CK-ISSUE-VALID>
发请求条件
<CK-INFLIGHT-COUNT>
在途计数
<CK-COVER-BACKPRESSURE>
背压等待

<FC-RESPONSE>
<CK-RESP-VALID>
响应 valid
<CK-RESP-DATA>
响应数据
<CK-GETGPA>
getGpa 选择

<FG-RECOVERY>

<FC-RECOVERY>
<CK-FLUSH>
flush 清空
<CK-RESET>
复位清空
<CK-COVER-RECOVERY>
恢复分箱

具体条件见 checks/monitor.svh；覆盖分箱逐项登记，安全条件不因覆盖而解除。
