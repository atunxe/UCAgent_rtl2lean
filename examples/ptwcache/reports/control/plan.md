# PtwCache 控制输出锥

clock 上升沿前采样，reset 异步高有效；初始寄存器不作零值假设。仅投影控制输入，sfence 三份同步；不假设输出。见证从复位开始。其余规格义务见原文与 README。

<FG-API>

<FC-INPUT-CONTRACT>

<CK-API-REQ>

严格检查接受拍无响应；另区分旧事务重叠。

<CK-API-REFILL>

回填拍不得接受新查询（P-REQ-ACCEPT）；不推断写入层数。

<CK-API-BITMAP>

冲突拍唤醒与请求均不能握手。

<FG-CORE>

<FC-BEHAVIOR>

<CK-COVER-BOUNDARY>

有效等待时分别观察无资源冲突的满流水、复位后空流水回填阻塞、唤醒冲突。

<FG-RECOVERY>

<FC-RECOVERY>

<CK-FLUSH-EFFECT>

严格检查 sfence 同拍无响应、入口关闭，随后一拍流水清空。

<CK-RESET-RECOVERY>

复位期间及释放首拍不能有有效响应。

<FG-OBSERVE>

<FC-OBSERVE>

<CK-PERF-COUNT>

复位后按握手历史累计入口阻塞事件，模 64，两拍后比较通道 6。
