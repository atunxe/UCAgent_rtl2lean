# 原 RTL 的 PMP 第 0 项配置输出锥

clock 上升沿，异步高有效复位，任意二值输入、任意 13 位初态，无环境缩窄。状态布局依 model.ir.json：数据位 0..5、排队选通 6、配置 R/W/X/A/L 为 7..12。

<FG-API>

<FC-CSR-CONTRACT>

<CK-CSR-CAPTURE>

地址 3A0 选通及可见数据按有效拍捕获，复位禁止选通。

<CK-NO-EFFECT>

未选通的提交拍配置不变。

<FC-OUTPUT-MAP>

<CK-OUTPUT-MAP>

任意状态的输出反映本项当前寄存器，复位时全零。

<FG-CORE>

<FC-PMP-CONFIG>

<CK-PMP-CFG>

未锁且选通时按规格规范化，检查所有可见配置位。

<FG-LOCK>

<FC-LOCK-IMMUTABILITY>

<CK-PMP-LOCK>

任意已锁状态无复位时下一步配置六位保持。

<FG-RECOVERY>

<FC-RESET-RECOVERY>

<CK-RESET>

复位沿及无时钟 settle 清空配置及待提交写。
