# TLB_1 响应控制锥
所有输入自由，异步高复位，clock 上升沿前采样。无环境假设。

<FG-LOAD>

<FC-LOOKUP>

<CK-EVENT-HIT>

首拍后复位外，四口响应 valid 等于前拍非复位、有效且未被 bits_kill 取消的请求集合。仅验证时序部分。

<FC-RECOVERY>

<CK-RESET>

复位采样时四口响应均无效。
