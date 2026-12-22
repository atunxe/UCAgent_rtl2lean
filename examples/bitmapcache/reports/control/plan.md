# BitmapCache 控制切片
clock 上升沿前输入与一步次态，reset 异步高，门控观察低相锁存输入。所有切点任意，无协议假设。位图取 477–481 行任一位的清零 mux，非清零分支自由。无存储阵列、跨拍数据或最终完成保证。
<FG-API>
<FC-INPUT-CONTRACT>
<CK-REQ-ACCEPT>
入口互斥、无取消时接收、推进和停顿保持
<FG-CORE>
<FC-LOOKUP-RESPONSE>
<CK-HIT-RESP>
任意命中向量的命中标志与最低路优先
<FC-REFILL-REPLACE>
<CK-REFILL-EVICT>
任意占用向量最低空路，满组按树历史选择
<FC-CONFIG-CLEAR>
<CK-BCLEAR>
位图写回单比特投影，清除优先于任意合并结果
<FG-RECOVERY>
<FC-FLUSH-RESET>
<CK-FLUSH>
五类取消源均清空两级有效位
<CK-RESET>
复位清空两级有效位和位图位
<FG-MBIST>
<FC-MBIST>
<CK-MBIST>
SRAM 确认时屏蔽功能读写，hold 禁写
<FG-CLOCK>
<FC-CLOCK-GATING>
<CK-CLOCKGATE>
门控锁存器输入四类使能
