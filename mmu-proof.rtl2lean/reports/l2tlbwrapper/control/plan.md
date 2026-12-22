# L2TLBWrapper 控制切片

上升沿前采样。入口和仲裁输出、flush、延迟 WFI 均自由；无环境约束。reset 高只清检查器历史。严格保持不因门控豁免。

<FG-CORE>

<FC-BEHAVIOR>

<CK-REQ-PRIORITY>

端口 0 请求时端口 1 不 ready；覆盖双请求且 0 获准。

<FC-MEMORY>

<CK-MEM-ALIGN>

任意有效 A 属于 64 字节边界。

<CK-MEM-GATE>

flush 或已延迟 WFI 时禁止 A；另查背压后 valid、地址和 source 保持到握手。覆盖门控解除后同地址再次呈现。
