# PtwCache 原规格审计

**counterexample** · blocked · 共 12 项

已审计批次累计 Lean 证明 4，覆盖见证 3，核验反例 4，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-API-REQ (L386) | assume / dut | counterexample | control | 未接受请求载荷保持；`resp` 不与接受同拍有效 · 严格同拍互斥被旧响应反驳；输入保持和本请求时延待核。 |
| CK-API-REFILL (L387) | assume / dut | conflict | control | `levelOH_*` 单热；回填单拍一层 · 只证回填阻塞入口；同拍可查与阻塞表述冲突，单层写与复制一致性未核。 |
| CK-API-BITMAP (L388) | assume / dut | conflict | control | 唤醒与回填同拍时 `ready=0` · 只证冲突双阻塞；唤醒保持和标签协议未核。 |
| CK-HIT-PRIO (L389) | assert / dut | missing | — | 命中层级与 ppn 按 L0→SP→L1→L2→L3 选择 |
| CK-REFILL-EFFECT (L390) | assert / dut | missing | — | 回填后同 VPN 查询命中并返回写入字段 |
| CK-BYPASS-FLAG (L391) | assert / dut | missing | — | 同 VPN 回填时 `bypassed` 置起且 `hit` 不变 |
| CK-BITMAP-CHECK (L392) | assert / dut | missing | — | 核查命中时返回 8 PTE 与正确 hitway/SPlevel |
| CK-PERF-COUNT (L393) | assert / dut | counterexample | control | `perf` 等于两拍前事件计数 · 通道 6 为事件脉冲，累计计数契约有反例。 |
| CK-COVER-BOUNDARY (L394) | cover / dut | conflict | control | 背压、回填和唤醒冲突可达 · 三项等待见证不包含同拍旁路、全未命中与完整协议检查。 |
| CK-FLUSH-EFFECT (L395) | assert / dut | counterexample | control | 冲刷后在途无 `resp` 且失效项不再命中 · sfence 同拍响应和入口握手反例；失效与 CSR 路径未核。 |
| CK-RESET-RECOVERY (L396) | assert / dut | conflict | control | 复位期间 `resp.valid=0`，释放后无伪命中 · 只证响应有效位，未证明重新回填前无伪命中。 |
| CK-DFT-BYPASS (L397) | assume / dut | conflict | — | DFT 端口无效时不影响功能路径 · 功能模式固定输入不能证明 DFT 隔离；门控 SRAM 整模转换受阻。 |

## 时钟结构检查

[review_required](clock_check/clocks.json) · 非主时钟正沿域 2，锁存器 2

## 局部证据与独立性复核

- [control](control/workflow_result.json) · slice · counterexample
