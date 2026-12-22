# TLB_1 原规格审计

**incomplete** · blocked · 共 11 项

已审计批次累计 Lean 证明 4，覆盖见证 0，核验反例 0，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-API-INPUT (L405) | assume / environment | environment | — | 复位后 2 拍稳定配置；valid 无 ready；PTW 单次响应 |
| CK-EVENT-HIT (L406) | assert / dut | conflict | load | 命中请求下一拍 valid 且 paddr 与参考一致 · 控制锥仅含 valid，未证所有地址 |
| CK-EVENT-MISS (L407) | assert / dut | missing | — | miss 当拍恰发一个 PTW 请求，响应后闭环 |
| CK-GPA-WAIT (L408) | assert / dut | conflict | — | 至多一个 GPA 事务；异 VPN 时 replay 且不发请求 · load/replay.log t426、428 在返回前相同 VPN/S2 两次发 getGpa；需确认下游合并责任 |
| CK-EXCP (L409) | assert / dut | conflict | access | 异常集合等于参考且 af>gpf>pf · 规格 L202 与 L409 对 PF/GPF 顺序不一致，权限切片仿真双故障输出 PF，未证完整参考集合 |
| CK-BYPASS (L410) | assert / dut | missing | — | 旁路命中结果与回填后查找一致 |
| CK-REFILL (L411) | assert / dut | missing | — | 写使能条件与 victim 等于参考；同拍屏蔽 |
| CK-FLUSH (L412) | assert / dut | missing | — | 失效集合等于参考且同拍不写 |
| CK-RESET (L413) | assert / dut | conflict | load | 复位清除有效状态；释放后 2 拍恢复 · 控制锥不含 48 项有效位与配置恢复 |
| CK-COVER-BOUNDARY (L414) | cover / dut | missing | — | 满项/4 口同拍/victim 边界可达 |
| CK-COVER-GPA (L415) | cover / dut | conflict | — | GPA 去重与 replay 可达 · 异 VPN replay 已仿真，同 VPN 未观察到接口去重 |

## 时钟结构检查

[no_clock_obstacle_detected](clock_check/clocks.json) · 非主时钟正沿域 0，锁存器 0

## 局部证据与独立性复核

- [load](load/workflow_result.json) · cone · verified
- [access](access/workflow_result.json) · slice · verified
