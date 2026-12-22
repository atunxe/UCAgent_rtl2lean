# PTWFilterEntry 原规格审计

**counterexample** · blocked · 共 9 项

已审计批次累计 Lean 证明 9，覆盖见证 4，核验反例 5，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-API-INPUT (L316) | assume / environment | conflict | monitor | lookup 有效期间 payload 稳定，PTW 响应与 CSR 合法 · 仅形式化了有效响应模式；CSR 切换、合法页表字段与旧响应约束需上游确认。 |
| CK-ACCEPT (L317) | assert / dut | counterexample | monitor, original | 接受集合与去重/分配规则一致 · 按文档模式 1 应取较细页级，实际按 S1 抑制。 |
| CK-ISSUE (L318) | assert / dut | counterexample | monitor, original | 每周期至多一个发射，payload 属于被选中条目，未重复发射 · 无 flush 或响应时，高优先级新请求仍可替换背压载荷。 |
| CK-REFILL (L319) | assert / dut | counterexample | monitor, original | 回收集合等于响应覆盖集合，完成指示与集合一致 · 空命中时 getGpa 可高；模式 1 页级语义待确认。 |
| CK-SUPPRESS (L320) | assert / dut | conflict | monitor, original | 同周期响应覆盖的 lookup 不产生新条目 · 空表模式 0 子集和四路定向场景不能覆盖所有响应与驻留组合。 |
| CK-COVER-BOUNDARY (L321) | cover / dut | partial | monitor | bank 满、4 路并发与多命中可达 |
| CK-HINT (L322) | assert / dut | counterexample | monitor, original | hint 索引与响应指示与条目状态一致 · 模式 1 的 S1 大页和 S2 小页重叠时 full 与文档不符。 |
| CK-FAST (L323) | assert / dut | conflict | monitor, original | 快速提示一拍延迟且编码符合匹配向量 · 前拍必要条件与定向逐槽检查不能覆盖任意轨迹下完整编码。 |
| CK-FLUSH (L324) | assert / dut | counterexample | monitor, original | flush/reset 后无有效条目、无完成脉冲 · flush 后旧响应可暴露无效槽的 getGpa。 |

## 时钟结构检查

[no_clock_obstacle_detected](clock_check/clocks.json) · 非主时钟正沿域 0，锁存器 0

## 局部证据与独立性复核

- [original](original/workflow_result.json) · full · verified
- [monitor](monitor/workflow_result.json) · slice · counterexample
