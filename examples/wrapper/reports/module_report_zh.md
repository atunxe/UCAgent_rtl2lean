# TlbStorageWrapper 原规格审计

**incomplete** · blocked · 共 9 项

已审计批次累计 Lean 证明 12，覆盖见证 0，核验反例 0，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-API-INPUT (L313) | assume / review | owner_review | range, scenarios | valid 与载荷在沿上稳定，无 X |
| CK-LOOKUP-HIT (L314) | assert / dut | partial | scenarios | 填充后同键查询命中，未填充键不命中 |
| CK-RESP-PAYLOAD (L315) | assert / dut | partial | scenarios | 响应 PPN/权限等于参考模型的命中项 |
| CK-REFILL-WRITE (L316) | assert / dut | partial | scenarios | 写后下一拍起同键查询可见 |
| CK-REPLACE-PLRU (L317) | assert / dut | conflict | scenarios | 受害路等于树形伪 LRU 模型输出 · 连续写前两次同路，前 48 写只访问 24 路；符合延迟触摸模型，需明确轮转窗口及是否允许连续覆盖。 |
| CK-SFENCE (L318) | assert / dut | partial | scenarios | 冲刷后匹配项必未命中、非匹配项保持 |
| CK-HFENCE (L319) | assert / dut | partial | scenarios | 冲刷后两阶段项按类别失效 |
| CK-RESET (L320) | assert / dut | conflict | scenarios | 复位期间有效位为 0，查询不命中 · 无读复位时保留旧 hit，首个有效查询未命中；需确认空闲采样约束，未验证四态 X。 |
| CK-COVER-BOUNDARY (L321) | cover / dut | partial | scenarios | 边界组合可达 |

## 时钟结构检查

[no_clock_obstacle_detected](clock_check/clocks.json) · 非主时钟正沿域 0，锁存器 0

## 局部证据与独立性复核

- [scenarios](scenarios/workflow_result.json) · full · verified
- [range](range/workflow_result.json) · cone · verified
