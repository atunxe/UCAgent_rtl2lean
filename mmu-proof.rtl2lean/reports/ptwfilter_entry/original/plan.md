# 原始顶层补充验证
clock 上升沿前采样。除 valid 等价对任意初态、输入成立，其余是明确选取零初态后经历异步高有效 reset 的有限场景，无环境约束。原始规格全部要求和边界覆盖见 plan_functions.md 与 module.json。
<FG-CORE>
<FC-ISSUE>
<CK-ISSUE>
满表按优先级发完不重发。
<FC-BEHAVIOR>
<CK-ACCEPT>
四路同键去重及驻留复用。
<CK-REFILL>
大页多命中与发射同拍。
<CK-SUPPRESS>
同拍大页抑制四路。
<CK-HINT>
所有输入、状态下响应 valid 等于 refill。
<CK-FAST>
逐槽单命中、未命中和两拍 flush。
<FG-RECOVERY>
<FC-RECOVERY>
<CK-FLUSH>
flush 与响应竞争、复位释放重新分配。
