# L2TlbPrefetch 原规格审计

**counterexample** · blocked · 共 8 项

已审计批次累计 Lean 证明 10，覆盖见证 4，核验反例 2，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-API-INPUT (L280) | assume / environment | conflict | — | 输入有效时页号稳定且无 X · 二态输入无法检查采样沿稳定时间和 X/Z；原始无宏 initial 无法转换，采用 SYNTHESIS，环境需集成确认。 |
| CK-CANDIDATE (L281) | assert / dut | partial | full | 下一拍输出载荷等于候选公式 |
| CK-DEDUP (L282) | assert / dut | partial | full | 历史命中不产生新有效请求 |
| CK-OUTPUT-HANDSHAKE (L283) | assert / dut | partial | full | 消费后历史写入与指针轮转正确 |
| CK-S2XLATE (L284) | assert / dut | partial | full | 输出模式等于实时配置编码 |
| CK-FLUSH (L285) | assert / dut | counterexample | full, monitor | flush 后输出有效与历史有效位为 0 · P-FLUSH 第196行要求指针保持且不写入。握手与 flush 同拍时，指针和历史数据确实更新，尽管有效位清零。两条反例均已回放。 |
| CK-RESET (L286) | assert / dut | partial | full | 复位期间输出有效与历史有效位为 0 |
| CK-COVER-BOUNDARY (L287) | cover / dut | partial | monitor | 背压、写满与回绕可达 |

## 时钟结构检查

[no_clock_obstacle_detected](clock_check/clocks.json) · 非主时钟正沿域 0，锁存器 0

## 局部证据与独立性复核

- [full](full/workflow_result.json) · full · verified
- [monitor](monitor/workflow_result.json) · slice · counterexample
