# BitmapCache 原规格审计

**incomplete** · blocked · 共 10 项

已审计批次累计 Lean 证明 8，覆盖见证 0，核验反例 0，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-API-INPUT (L371) | assume / environment | environment | — | `req.valid` 时载荷稳定，且 `flush` 不与需完成请求同周期 |
| CK-REQ-ACCEPT (L372) | assert / dut | partial | control | `refill.valid` 或响应未消费时 `req.ready` 为低；接受后请求不被静默丢弃 |
| CK-HIT-RESP (L373) | assert / dut | partial | control | 响应与参考模型的 `hit`/`cfs`/`order` 一致且顺序保持 |
| CK-REFILL-EVICT (L374) | assert / dut | conflict | control | 重填只写受害路，位图与替换状态按规则更新 · RTL t=137 flush 同拍门控关闭而位图仍置位，t=139 已清除旧行再次命中 |
| CK-BCLEAR (L375) | assert / dut | partial | control | 清除后至下一次重填前查询均未命中 |
| CK-FLUSH (L376) | assert / dut | partial | control | `flush` 后在途事务不产生完成，响应有效撤销 |
| CK-RESET (L377) | assert / dut | partial | control | 复位后位图与替换状态为初值，首查询未命中 |
| CK-MBIST (L378) | assert / dut | conflict | control | MBIST 访问不改变功能响应的正确性 · RTL t=161：测试写后原功能数据 88 变为 34，恢复协议待确认 |
| CK-CLOCKGATE (L379) | assert / dut | partial | control | SRAM 时钟使能等于“功能读接受或非 `flush` 重填或 MBIST 请求或测试使能” |
| CK-COVER-BOUNDARY (L380) | cover / dut | missing | — | 空组、满组、反压三类边界可达 |

## 时钟结构检查

[review_required](clock_check/clocks.json) · 非主时钟正沿域 1，锁存器 1

## 局部证据与独立性复核

- [control](control/workflow_result.json) · slice · verified
