# LLPTW 原规格审计

**audit_error** · blocked · 共 14 项

已审计批次累计 Lean 证明 11，覆盖见证 6，核验反例 8，审计错误 1。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-API-INPUT (L452) | assume / environment | environment | — | 入口握手与 payload 稳定 |
| CK-EVENT-RESULT (L453) | assert / dut | partial | result | 结果字段与参考一致 |
| CK-OUT-HANDSHAKE (L454) | assert / dut | counterexample | conflict, observed, slots | 结果 valid 保持至 ready · t7→8 背压期结果 ID、VPN 和 AF 改变。 |
| CK-RECOVERY (L455) | assert / dut | counterexample | conflict, dispatch, observed | flush/reset 后无残留有效输出 · t43 flush 与返回同拍结果和 cache 未撤销；t44 清空。 |
| CK-DUP-MERGE (L456) | assert / dut | conflict | merge | 合并仅产生一次内存读取 · t64→65 等待合并实际占第二槽，与 P-DUP 不额外占槽冲突。 |
| CK-PMP-FAULT (L457) | assert / dut | partial | fault | 访问故障置 `af` 且跳过读取 |
| CK-BITMAP-CFG (L458) | assert / dut | counterexample | config, conflict, observed | 位图请求受 BME/CMODE 门控 · t30 CMODE 置位后仍有位图请求，t31 握手。 |
| CK-BACKPRESSURE (L459) | assert / dut | partial | slots | 满槽时 `io_in_ready` 为低 |
| CK-COVER-BOUNDARY (L460) | cover / dut | partial | events | 边界组合可达 |
| CK-PERF-OBS (L461) | cover / dut | partial | events | 性能事件可达 |
| CK-HPTW-REQ (L462) | assert / dut | partial | dispatch | HPTW 请求不悬空 |
| CK-HPTW-RESP (L463) | assert / dut | partial | fault | HPTW 响应字段正确 |
| CK-CACHE (L464) | assert / dut | counterexample | conflict, observed, slots | cache 通知保持至 ready · t17→18 背压时 VPN 被多槽按位或，握手释放指针也错误。 |
| CK-CSR (L465) | assert / dut | conflict | config | CSR 配置实时生效 · 同一位图场景冲突；需确认在途时配置变更协议。 |

## 时钟结构检查

[preflight_error](clock_check/error.txt) · Yosys preflight failed, see @PROJECTS@/mmu-cex-check-20261221/check/llptw/module/clock_check/yosys.log

## 局部证据与独立性复核

- [dispatch](dispatch/workflow_result.json) · slice · verified
- [slots](slots/workflow_result.json) · slice · verified
- [fault](fault/workflow_result.json) · slice · verified
- [config](config/workflow_result.json) · slice · verified
- [merge](merge/workflow_result.json) · slice · verified
- [result](result/workflow_result.json) · slice · verified
- [events](events/workflow_result.json) · slice · verified
- [conflict](conflict/workflow_result.json) · slice · counterexample
- [observed](observed/workflow_result.json) · slice · counterexample
