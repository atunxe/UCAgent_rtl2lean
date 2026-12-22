# PTW 定向切片：只放开 check_directed.sv 模块端口，其余输入取零。命中比较仅部分条目 0 字段，响应保持仅检查 valid、执行权限、PPN 高位、层级、来源与模式。

clock 上升沿前采样，reset 高有效，首次复位后启用。仅约束等待中持续 valid 的请求载荷；不假设对端延迟和返回值。断言为各 CK 的必要条件，覆盖不是安全证明。

<FG-API>

<FC-REQUEST-CONTRACT>

<CK-API-INPUT>

请求载荷稳定假设 

<CK-REQ-ACCEPT>

仅 valid&ready 同拍接受 

<FG-CORE>

<FC-STAGE1>

<CK-S1-WALK>

一阶段翻译与故障 

<CK-S1-HIT>

命中旁路结果 

<CK-COVER-BOUNDARY>

背压与层级边界可达 

<FC-STAGE2>

<CK-GWALK>

G 阶段合并与故障 

<FC-LLPTW>

<CK-LLPTW>

下一级请求条件 

<FC-BITMAP>

<CK-BITMAP>

`cf` 合并 

<FC-PMP>

<CK-PMP>

访问故障置位 

<FC-RESPONSE>

<CK-RESP-RESULT>

响应载荷保持与分类 

<FC-REFILL>

<CK-REFILL>

refill 一致性 

<FG-RECOVERY>

<FC-RECOVERY>

<CK-FLUSH>

flush 取消与恢复 

<FG-OBSERVE>

<FC-PERF>

<CK-PERF>

性能事件可达 
