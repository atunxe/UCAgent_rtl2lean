# L2TLBWrapper 原规格审计

**counterexample** · blocked · 共 18 项

已审计批次累计 Lean 证明 5，覆盖见证 3，核验反例 2，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-REQ-HANDSHAKE (L420) | assume / environment | environment | — | 未 ready 时请求 payload 保持稳定 |
| CK-REQ-PRIORITY (L421) | assert / dut | conflict | control | 端口 0 有效时端口 1 不得获得接受 · 摘要及第156行允许双接受，与优先级和实际互斥冲突。 |
| CK-RESP-PORT (L422) | assert / dut | conflict | — | 响应来源与请求端口一致 · 仍需页表参考模型及端口0背压、flush期间全部响应域保持验证。 |
| CK-RESP-P1-NOREADY (L423) | assert / dut | missing | — | 端口 1 每个有效响应当拍被消费 |
| CK-MISS-REPLAY (L424) | assert / dut | missing | — | 每个未命中请求最多一个最终响应 |
| CK-MEM-GATE (L425) | assert / dut | counterexample | control | flush/WFI 时 `mem.a.valid` 为低 · 原规格第451行要求背压保持，但延迟 WFI 和 flush 在背压中撤销 A.valid。原顶层 pmp1.log 第19拍、pmp2.log 第20拍；不可自动豁免。 |
| CK-MEM-ALIGN (L426) | assert / dut | partial | control | `mem.a.address[5:0] == 0` |
| CK-D-BITS (L427) | assume / environment | environment | — | 每个 `mem.d` 对应唯一已发源标识 |
| CK-FLUSH-DRAIN (L428) | assert / dut | missing | — | flush 后不形成旧配置的新完成 |
| CK-CSR-LATCH (L429) | assert / dut | missing | — | 配置改变后至少两拍才影响新事务 |
| CK-PREFETCH-HISTORY (L430) | assert / dut | counterexample | prefetch | 4 行历史内的下一行不重复预取 · 预取器连续命中同一下一行时，比较旧历史遗漏同拍握手；切片第6拍反例，须核对上层可达性。 |
| CK-WFI-SAFE (L431) | assert / dut | conflict | pipeline | 在途响应清零后两拍内 `wfi_safe` 为高 · 等待位是切点，仍缺真实在途事务与16位标志的一致性证明。 |
| CK-PERF-PIPE (L432) | assert / dut | partial | pipeline | `perf` 等于内部值延迟两拍 |
| CK-BIST-QUIESCE (L433) | assume / environment | environment | — | BIST 与功能流量不同时有效 |
| CK-COVER-BOUNDARY (L434) | cover / dut | missing | — | 边界分箱可达 |
| CK-COVER-RECOVERY (L435) | cover / dut | missing | — | 恢复分箱可达 |
| CK-COVER-CONFIG (L436) | cover / dut | missing | — | 配置分箱可达 |
| CK-COVER-DFT (L437) | cover / dut | missing | — | BIST 分箱可达 |

## 时钟结构检查

[review_required](clock_check/clocks.json) · 非主时钟正沿域 3，锁存器 3

## 局部证据与独立性复核

- [control](control/workflow_result.json) · slice · counterexample
- [pipeline](pipeline/workflow_result.json) · slice · verified
- [prefetch](prefetch/workflow_result.json) · slice · counterexample

## 仿真记录复核（不计入 Lean）

- [wrapper_a](simulation.0/trace_result.json) · 退出码 3 · 异常拍 [] · {'same_address_accepted': []}
- [wrapper_a](simulation.1/trace_result.json) · 退出码 3 · 异常拍 [] · {'same_address_accepted': []}
