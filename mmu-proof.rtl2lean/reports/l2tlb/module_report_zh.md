# L2TLB 原规格审计

**counterexample** · blocked · 共 16 项

已审计批次累计 Lean 证明 3，覆盖见证 4，核验反例 1，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-API-REQ (L406) | assume / environment | environment | — | 接受时 payload 稳定且无 X |
| CK-API-RESP-READY (L407) | assume / dut | conflict | — | 端口 0 反压时 valid/payload 保持 · 严格端口0背压保持与flush撤销冲突，run3第24、run4第33拍；未获豁免。 |
| CK-ADMIT-COUNT (L408) | assert / dut | missing | — | `tlbCounter` 等于接受减消费且不超过 40 |
| CK-LOOKUP-HIT (L409) | assert / dut | missing | — | 命中扇区与参考模型一致 |
| CK-LOOKUP-MISS (L410) | assert / dut | missing | — | 未命中不被当作稳定命中 |
| CK-MISS-DISPATCH (L411) | assert / dut | missing | — | 未命中进入预期遍历器 |
| CK-MEM-REQ-FORMAT (L412) | assert / dut | counterexample | gate | `mem.a` 地址 64 字节对齐且源 ID 合法 · 正文A严格保持与WFI门控冲突，Gate第3拍及run1第21拍；地址对齐和ID透传本身未失败。 |
| CK-MEM-RESP-ASSEMBLE (L413) | assert / dut | missing | — | 两拍数据按序拼成 512 位扇区 |
| CK-RESP-COMPLETE (L414) | assert / dut | missing | — | 每事务在正确端口完成一次 |
| CK-FLUSH-DRAIN (L415) | assert / dut | conflict | drain | flush 后旧响应不写回 · 只证回填选择，未闭合标记历史至SRAM写入；sfence到内部flush实测两拍，正文写一拍。 |
| CK-WFI-SAFE (L416) | assert / dut | partial | gate | 无在途响应后两拍内 wfiSafe |
| CK-CSR-PERM (L417) | assert / dut | missing | — | 权限与异常标志与配置一致 |
| CK-PERF-COUNTER (L418) | cover / dut | missing | — | 19 个计数可达非零 |
| CK-DFT-PASS (L419) | cover / dut | missing | — | 三个 bore 通道可达 |
| CK-COVER-BOUNDARY (L420) | cover / dut | missing | — | 旁路、满队列、端口阻塞可达 |
| CK-COVER-RECOVERY (L421) | cover / dut | missing | — | flush/WFI 恢复路径可达 |

## 时钟结构检查

[review_required](clock_check/clocks.json) · 非主时钟正沿域 3，锁存器 3

## 局部证据与独立性复核

- [gate](gate/workflow_result.json) · slice · counterexample
- [drain](drain/workflow_result.json) · slice · verified
