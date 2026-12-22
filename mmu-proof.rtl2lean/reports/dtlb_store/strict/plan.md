# 固定激励复核 P-RESET、P-PERF

上升沿前采样。相位 0–2 复位，3–5 空闲，Sv39 S 模式。6 端口 0 请求与 kill 同拍，7 撤销，8–10 双端口请求，11–12 热复位。PTW 在窗口内无返回。仅核对规格严格解读。

<FG-CORE>

<FC-MISS-PTW>

<CK-MISS-PTW>

相位 7 不应因被取消的请求发起 PTW。

<FC-PERF>

<CK-PERF>

相位 12 即第一个复位沿后应清零。
