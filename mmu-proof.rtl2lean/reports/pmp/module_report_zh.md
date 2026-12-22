# PMP 原规格审计

**incomplete** · blocked · 共 13 项

已审计批次累计 Lean 证明 18，覆盖见证 1，核验反例 0，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-CSR-ACCEPT (L374) | assume / environment | environment | packed | 写有效拍 addr/data 稳定且已知 |
| CK-CSR-CAPTURE (L375) | assert / dut | partial | byte, packed | 写有效且地址匹配后 2 周期目标输出等于写入模型 |
| CK-PMP-CFG (L376) | assert / dut | partial | byte, packed | 未锁条目配置字节等于规范化后的写数据 |
| CK-PMP-ADDR (L377) | assert / dut | partial | packed | 未锁地址等于写数据低 46 位 |
| CK-PMP-MASK (L378) | assert / dut | conflict | packed | 掩码等于规定公式结果 · 第165行的未解锁和 TOR 与第169、173、934行不一致；按未锁且新 A[1]=1 解释，待规格确认。 |
| CK-PMP-LOCK (L379) | assert / dut | partial | byte, packed | L=1 后条目输出不随写变化 |
| CK-PMA-CFG (L380) | assert / dut | partial | packed | PMA 属性字节按同规则更新 |
| CK-PMA-ADDR (L381) | assert / dut | partial | packed | PMA 地址按锁规则更新 |
| CK-PMA-MASK (L382) | assert / dut | conflict | packed | PMA 掩码等于规定公式结果 · 第219行未解锁与锁定保持冲突，按未锁且新 A[1]=1 检查。 |
| CK-RESET (L383) | assert / dut | conflict | byte, packed | 复位期间及释放首拍输出等于默认表 · 首次回放从高复位起步，周期0 entry32 为 0 而非 0xFFF；显式 0→1 复位后回放匹配，仍需确认平台上电复位协议。 |
| CK-OUTPUT-MAP (L384) | assert / dut | partial | byte, packed | 输出与配置寄存器逐位一致 |
| CK-NO-EFFECT (L385) | assert / dut | partial | byte, packed | 未映射地址写不改变任何输出 |
| CK-COVER-BOUNDARY (L386) | cover / dut | partial | packed | 边界取值可达且检查通过 |

## 时钟结构检查

[no_clock_obstacle_detected](clock_check/clocks.json) · 非主时钟正沿域 0，锁存器 0

## 局部证据与独立性复核

- [packed](packed/workflow_result.json) · slice · open_or_bounded
- [byte](byte/workflow_result.json) · cone · verified
