# 全输入控制锥

clock 上升沿前采样，reset 高有效，首个复位后检查；所有输入自由，无环境假设。部分条目 0 字段与控制面必要条件；对端义务仍需独立确认。

<FG-API>

<FC-REQUEST-CONTRACT>

<CK-REQ-ACCEPT>

No outgoing transaction without an accepted live request.

<FG-CORE>

<FC-STAGE1>

<CK-S1-HIT>

Selected entry zero fields and index match the accepted entries.

<FC-STAGE2>

<CK-GWALK>

A recorded guest page fault reaches the response.

<FC-LLPTW>

<CK-LLPTW>

Handoff requires a live level one request with matching identity.

<FC-BITMAP>

<CK-BITMAP>

Recorded bitmap failure reaches an ordinary response.

<FC-PMP>

<CK-PMP>

Denied first ordinary read reports access fault before any PTE return.

<FG-RECOVERY>

<FC-RECOVERY>

<CK-FLUSH>

After cancellation the next sample is ready with no old response.
