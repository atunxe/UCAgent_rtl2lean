# PTWFilterEntry
详见 plan_original.md。上升沿前采样，异步高有效复位。无公平性限制。
<FG-API>
<FC-INPUT-CONTRACT>
<CK-API-INPUT>
响应模式 0/1/2；其他环境契约待审。
<FG-CORE>
<FC-ISSUE>
<CK-ISSUE>
最高未发优先，不重发，背压保持。
<FC-BEHAVIOR>
<CK-ACCEPT>
去重、最高空槽与覆盖过滤。
<CK-REFILL>
回收与覆盖一致，空命中无 getGpa。
<CK-SUPPRESS>
响应同拍抑制分配。
<CK-HINT>
分配及复用索引、满与完成指示。
<CK-FAST>
快速提示一拍延迟、编码和取消。
<CK-COVER-BOUNDARY>
满、四路、多命中与抑制。
<FG-RECOVERY>
<FC-RECOVERY>
<CK-FLUSH>
清空后无请求及完成。
