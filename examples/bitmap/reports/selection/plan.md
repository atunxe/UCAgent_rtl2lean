# Bitmap 组合选择切片
原 RTL 行 301–303、336–354、600–602、2923–2924；clock 沿前，所有状态编码及 wakeup_stall 均任意，无复位前提。
<FG-API>
<FC-REQ-CONTRACT>
<CK-REQ-READY>
All states: ready iff an empty slot exists.
<FG-CORE>
<FC-RESP>
<CK-RESP-ORDER>
All states: an unstalled completed slot wins in ascending order.
