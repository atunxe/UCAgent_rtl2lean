# L2TlbMissQueue 原规格审计

**incomplete** · blocked · 共 7 项

已审计批次累计 Lean 证明 9，覆盖见证 1，核验反例 0，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-API-INPUT (L279) | assume / environment | environment | boundary, data, positions | valid 未 ready 时载荷保持 |
| CK-ENQ-STORE (L280) | assert / dut | conflict | boundary, data, positions | 接受项按序进入且不丢失 · 控制锥已检查占用；任意历史实际写入与只消费一次仍待证。 |
| CK-FIFO-ORDER (L281) | assert / dut | conflict | boundary, data, positions | 出口顺序等于入队顺序 · 混合流为定向对照；任意历史队列精化未证明。 |
| CK-EGRESS-PAYLOAD (L282) | assert / dut | conflict | boundary, data, positions | 出口字段等于该次入队载荷，固定 0 字段保持 0 · 原顶层未定义位独立性检查失败；切片仅定向检查，任意历史待证。 |
| CK-BOUNDARY (L283) | cover / dut | partial | boundary, data, positions | 满/空/同拍/回绕可达 |
| CK-FLUSH (L284) | assert / dut | conflict | boundary, data, positions | 刷新后无旧项可被消费 · 当拍握手可发生，保留效果被取消；系统容忍性及任意历史无旧数据待核。 |
| CK-RESET (L285) | assert / dut | conflict | boundary, data, positions | 复位后为空且可接受 · 已核对控制清空，首项数据为定向检查。 |

## 时钟结构检查

[no_clock_obstacle_detected](clock_check/clocks.json) · 非主时钟正沿域 0，锁存器 0

## 局部证据与独立性复核

- [boundary](boundary/workflow_result.json) · cone · open_or_bounded
- [positions](positions/workflow_result.json) · cone · open_or_bounded
- [data](data/workflow_result.json) · slice · open_or_bounded
