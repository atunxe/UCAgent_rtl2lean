# PTWRepeaterNB 原规格审计

**counterexample** · blocked · 共 10 项

已审计批次累计 Lean 证明 7，覆盖见证 29，核验反例 3，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-API-REQ (L297) | assume / environment | conflict | api | valid 期间 vpn、s2xlate 保持到握手或清零 · 输入稳定性及返回身份待系统确认，安全证明未使用环境假设。 |
| CK-REQ-ACCEPT (L298) | assert / dut | counterexample | core, race | 入口接受后下一周期目标 valid 与载荷正确，接受后释放 · 严格入口握手蕴含下拍转发与清零同沿丢弃冲突，见 p0。 |
| CK-REQ-BACKPRESSURE (L299) | assert / dut | partial | core | 占用期间 ready 为 0 且 valid/载荷保持 |
| CK-RESP-ACCEPT (L300) | assert / dut | counterexample | core, race | 响应进入后下一周期 TLB valid 与全字段正确，消费后释放 · 严格响应握手蕴含下拍交付与清零同沿丢弃冲突，见 p1。 |
| CK-RESP-BACKPRESSURE (L301) | assert / dut | partial | core | 缓冲占用期间 ready 为 0 且载荷保持 |
| CK-FLUSH (L302) | assert / dut | partial | core | 维护源有效后约 3 周期清除占用，已完成事务不回滚 |
| CK-FLUSH-RACE (L303) | assert / dut | conflict | core | 同拍竞争时清零优先于未完成保持，已握手事务保留 · 须明确已握手保留指对端完成还是入口接受；OPEN-FLUSH-01 旧响应仍可回送。 |
| CK-RESET (L304) | assert / dut | counterexample | core, race | 复位立即 ready=1、valid=0，释放后恢复空闲 · 异步清空不保证释放首拍事务存活，见 p2 及 OPEN-RESET-01。 |
| CK-COVER-BOUNDARY (L305) | cover / dut | partial | api, race | 满槽、背靠背、双占用、复位释放首拍可达 |
| CK-COVER-FLUSH (L306) | cover / dut | partial | api, race | 五路维护源与在途状态交叉可达 |

## 时钟结构检查

[no_clock_obstacle_detected](clock_check/clocks.json) · 非主时钟正沿域 0，锁存器 0

## 局部证据与独立性复核

- [core](core/workflow_result.json) · full · verified
- [api](api/workflow_result.json) · slice · verified
- [race](race/workflow_result.json) · slice · counterexample
