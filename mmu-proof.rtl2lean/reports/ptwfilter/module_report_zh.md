# PTWFilter 原规格审计

**counterexample** · blocked · 共 16 项

已审计批次累计 Lean 证明 2，覆盖见证 16，核验反例 5，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-API-INPUT (L330) | assume / environment | environment | monitor | 输入协议与 payload 稳定 |
| CK-ACCEPT-READY (L331) | assert / dut | partial | credit, monitor, original | ready 与占用/valid 关系 |
| CK-ENQ-PAYLOAD (L332) | assert / dut | counterexample | burst, monitor | 入队 payload 与请求一致 · 连续第九笔接受后队列已满，需确认丢单及重新提交策略 |
| CK-DUP-FILTER (L333) | assert / dut | partial | monitor | 重复请求不入队 |
| CK-ISSUE-VALID (L334) | assert / dut | counterexample | monitor | 发请求条件与 payload=head · 背压中的 valid 在 flush 后撤销，严格保持冲突 |
| CK-INFLIGHT-COUNT (L335) | assert / dut | counterexample | monitor | 在途计数正确且不超 8 · flush 后旧返回引发下溢，需确认上游取消协议 |
| CK-RESP-VALID (L336) | assert / dut | conflict | monitor | 响应 valid 与匹配等价 · 匹配向量尚需独立全模式地址参考模型 |
| CK-RESP-DATA (L337) | assert / dut | partial | monitor | 响应数据和清除正确 |
| CK-GETGPA (L338) | assert / dut | partial | monitor | getGpa 来自命中槽 |
| CK-FLUSH (L339) | assert / dut | counterexample | monitor | flush 清空且抑制响应 · 生效沿与匹配返回重叠，下一拍出现残留响应 |
| CK-RESET (L340) | assert / dut | partial | monitor | 复位清空状态 |
| CK-CFG-LIVE (L341) | assert / dut | conflict | monitor | 实时上下文匹配 · 混合模式 VMID 来源及 CSR 高位语义待确认 |
| CK-COVER-BOUNDARY (L342) | cover / dut | conflict | monitor | 容量边界可达 · 满时同拍接受与 ready 定义冲突；另已覆盖到达满态 |
| CK-COVER-BACKPRESSURE (L343) | cover / dut | partial | monitor | 背压等待可达 |
| CK-COVER-FILTER (L344) | cover / dut | partial | monitor | 过滤分箱可达 |
| CK-COVER-RECOVERY (L345) | cover / dut | partial | monitor | 恢复分箱可达 |

## 时钟结构检查

[no_clock_obstacle_detected](clock_check/clocks.json) · 非主时钟正沿域 0，锁存器 0

## 局部证据与独立性复核

- [original](original/workflow_result.json) · full · verified
- [burst](burst/workflow_result.json) · slice · counterexample
- [monitor](monitor/workflow_result.json) · slice · counterexample
- [credit](credit/workflow_result.json) · cone · verified
