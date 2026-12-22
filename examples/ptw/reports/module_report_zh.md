# PTW 原规格审计

**counterexample** · blocked · 共 13 项

已审计批次累计 Lean 证明 3，覆盖见证 31，核验反例 6，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-API-INPUT (L422) | assume / environment | conflict | directed, transactions | `request.valid` 时载荷稳定 · 无宏视图初始化无法转换；等待请求稳定只覆盖部分契约，对端返回和无效拍数据保持未确认。Picker 首拍复位采样不一致，显式复位沿的独立 RTL 对照通过。 |
| CK-REQ-ACCEPT (L423) | assert / dut | partial | control, directed, transactions | 仅 valid&ready 同拍接受 |
| CK-S1-WALK (L424) | assert / dut | counterexample | directed, transactions | 叶节点翻译与故障符合参考模型 · 返回后改变无效拍 PTE 数据影响叶 PPN；缺完整页表参考模型。 |
| CK-S1-HIT (L425) | assert / dut | partial | control, directed, transactions | 命中旁路条目用于响应 |
| CK-GWALK (L426) | assert / dut | partial | control, directed, transactions | G 阶段合并与 `gpf`/`gaf` 正确 |
| CK-LLPTW (L427) | assert / dut | conflict | control, directed, interfaces, transactions | `llptw` 仅在条件满足时有效 · 交接端口身份一致不能推出层级和无故障条件。 |
| CK-BITMAP (L428) | assert / dut | partial | control, directed, transactions | `cf` 正确合并 |
| CK-PMP (L429) | assert / dut | conflict | control, directed, interfaces, transactions | 访问故障正确置位 · 地址一致不能推出拒绝与 MMIO 故障置位，需对端采样契约。 |
| CK-RESP-RESULT (L430) | assert / dut | counterexample | directed, transactions | 响应载荷保持且分类正确 · 背压时实时存储器输入改变响应权限，需确认数据有效期及完整分类。 |
| CK-REFILL (L431) | assert / dut | counterexample | directed, interfaces, transactions | refill 与上下文一致 · stage1Hit 旁路可能沿用前一事务 VPN。端口同源不能证明与请求历史一致。 |
| CK-FLUSH (L432) | assert / dut | conflict | control, directed, transactions | flush 取消且可恢复 · 旧响应跨事务隔离未证；响应背压与取消同拍仍可见，下一拍撤销。严格保持与取消优先级待裁定。 |
| CK-COVER-BOUNDARY (L433) | cover / dut | conflict | directed, transactions | 背压与层级边界可达 · 旁路条目 0 的等待分箱不代表各层级实际遍历全部可达。 |
| CK-PERF (L434) | cover / dut | conflict | directed, transactions | 性能事件可达 · 索引语义及交叉覆盖仍待确认。 |

## 时钟结构检查

[no_clock_obstacle_detected](clock_check/clocks.json) · 非主时钟正沿域 0，锁存器 0

## 局部证据与独立性复核

- [interfaces](interfaces/workflow_result.json) · full · verified
- [transactions](transactions/workflow_result.json) · cone · counterexample
- [directed](directed/workflow_result.json) · slice · counterexample
- [control](control/workflow_result.json) · cone · open_or_bounded
