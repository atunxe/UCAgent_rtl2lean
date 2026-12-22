# TLBFA 原规格审计

**counterexample** · blocked · 共 6 项

已审计批次累计 Lean 证明 3，覆盖见证 7，核验反例 1，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-API-INPUT (L287) | assume / environment | conflict | transactions, vectors | `csr.ctx`/请求在采样沿稳定 · 沿稳定与无 X/Z 为外部要求，未取得独立时序证据。 |
| CK-EVENT-RESULT (L288) | assert / dut | conflict | transactions, vectors | 命中表项字段等于响应 · 定向叶项向量不覆盖全输入，事务断言未证。 |
| CK-REFILL-VISIBLE (L289) | assert / dut | conflict | transactions, vectors | 重填下一拍可见且同拍屏蔽该路 · 路号扫描为固定载荷，任意历史写与 touch 尚未证明。 |
| CK-RECOVERY (L290) | assert / dut | conflict | transactions, vectors | fence 清除匹配项且优先于同路重填 · 只检查整空间失效场景，地址、标识符与非匹配保持未闭合。 |
| CK-RESET (L291) | assert / dut | counterexample | transactions, vectors | 复位后无命中 · 已命中后无请求复位仍保留旧 hit 和 PPN，Verilator 复现。 |
| CK-COVER-BOUNDARY (L292) | cover / dut | partial | transactions, vectors | 路号与多命中边界可达 |

## 时钟结构检查

[no_clock_obstacle_detected](clock_check/clocks.json) · 非主时钟正沿域 0，锁存器 0

## 局部证据与独立性复核

- [transactions](transactions/workflow_result.json) · slice · counterexample
- [vectors](vectors/workflow_result.json) · full · open_or_bounded
