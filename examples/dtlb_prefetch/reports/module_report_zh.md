# TLB_3 原规格审计

**counterexample** · blocked · 共 14 项

已审计批次累计 Lean 证明 4，覆盖见证 6，核验反例 1，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-REQ-ACCEPT (L345) | assume / environment | environment | — | 入口有效与地址稳定 |
| CK-RESP-VALID (L346) | assert / dut | partial | ports | 响应有效等于上一拍请求有效 |
| CK-LOOKUP-PADDR (L347) | assert / dut | missing | — | 翻译使能时 paddr 为 PPN 与低 12 位拼接 |
| CK-MISS-DECIDE (L348) | assert / dut | missing | — | miss 与命中/翻译使能/异常条件一致 |
| CK-PTW-REQ (L349) | assert / dut | missing | — | 未命中未被满足时发出字段正确的请求 |
| CK-PTW-BYPASS-REFILL (L350) | assert / dut | missing | — | 旁路命中抑制重复请求，回填受失效阻止 |
| CK-ACCESS-FAULT (L351) | assert / dut | conflict | access | 异常输出与权限参考一致 · 已证明 load 权限单元，未证明顶层选择及异常合并。 |
| CK-PBMT (L352) | assert / dut | counterexample | access | pbmt 按 S2 优先、否则 S1 选择 · S1=1 S2=2 时双阶段输出 1，规格要求 S2 优先。Lean 切片反例，原 RTL 顶层旁路和回填命中均复现。 |
| CK-SFENCE (L353) | assert / dut | missing | — | 失效后匹配项不再命中，全局项保留 |
| CK-REDIRECT (L354) | assert / dut | missing | — | 重定向后过期 GPA 请求被清除或重放 |
| CK-RESET (L355) | assert / dut | conflict | ports | 复位后响应有效与表项有效清零 · 响应有效清零已证，48 项有效位尚未全证。 |
| CK-PMP (L356) | assert / dut | partial | ports | pmp 观察口镜像响应地址与 dmode |
| CK-COVER-WAIT (L357) | cover / dut | partial | reach | PTW 等待条件可达 |
| CK-COVER-CONFIG (L358) | cover / dut | partial | reach | 翻译使能与 s2xlate 配置可达 |

## 时钟结构检查

[no_clock_obstacle_detected](clock_check/clocks.json) · 非主时钟正沿域 0，锁存器 0

## 局部证据与独立性复核

- [ports](ports/workflow_result.json) · cone · verified
- [access](access/workflow_result.json) · slice · counterexample
- [reach](reach/workflow_result.json) · slice · verified
