# TLB_2 原规格审计

**counterexample** · blocked · 共 11 项

已审计批次累计 Lean 证明 5，覆盖见证 0，核验反例 2，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-API-INPUT (L407) | assume / environment | environment | — | valid 期间 payload 稳定、无 ready 依赖 |
| CK-EVENT-TRANSLATE (L408) | assert / dut | conflict | outputs | resp_valid 对应上一拍请求，地址与 miss 正确 · 仅有效时序已证，地址、旁路与 miss 未全证。 |
| CK-MISS-PTW (L409) | assert / dut | counterexample | strict | 未命中且未 kill 时请求 PTW，且不重复 · 请求拍 kill 脉冲未阻止响应拍 PTW，需确认 kill 采样协议。 |
| CK-REFILL (L410) | assert / dut | missing | — | 回填仅在门控成立时写入 |
| CK-PERM (L411) | assert / dut | missing | — | 异常集合与命令/权限一致 |
| CK-GPA (L412) | assert / dut | missing | — | GPA 匹配时 gpaddr 正确或要求重放 |
| CK-FLUSH (L413) | assert / dut | missing | — | 失效范围内项不再命中 |
| CK-RESET (L414) | assert / dut | conflict | outputs | 复位清除有效状态且不产生响应 · 已证响应抑制；存储及 GPA 清除未全证，另见 kill、计数冲突。 |
| CK-PMP (L415) | assert / dut | conflict | outputs | pmp 输出与响应同拍一致 · 有效、地址、命令已证；模式选择待证。 |
| CK-COVER-BOUNDARY (L416) | cover / dut | missing | — | 边界与同拍竞争可达 |
| CK-PERF (L852) | assert / dut | counterexample | outputs, strict | 计数与事件一致 · 严格复位清零反例；已证高位为零不代表事件计数正确。 |

## 时钟结构检查

[no_clock_obstacle_detected](clock_check/clocks.json) · 非主时钟正沿域 0，锁存器 0

## 局部证据与独立性复核

- [outputs](outputs/workflow_result.json) · cone · verified
- [strict](strict/workflow_result.json) · slice · counterexample
