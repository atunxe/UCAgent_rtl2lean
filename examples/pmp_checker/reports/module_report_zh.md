# PMPChecker 原规格审计

**counterexample** · blocked · 共 13 项

已审计批次累计 Lean 证明 18，覆盖见证 10，核验反例 2，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-API-INPUT (L356) | assume / environment | environment | — | 采样时输入稳定且不含 X |
| CK-PMP-HIT (L357) | assert / dut | counterexample | indexed, vectors | 逐条 PMP 命中与参考模型一致 · 原文134行对10编码自相矛盾，140行全1掩码描述与掩码公式冲突，两例均回放复现。 |
| CK-PMA-HIT (L358) | assert / dut | partial | indexed, permissions | 逐条 PMA 命中与参考模型一致 |
| CK-PMP-VERDICT (L359) | assert / dut | partial | permissions | 最低索引 PMP 权限与锁定旁路正确 |
| CK-PMA-ATTR (L360) | assert / dut | partial | permissions | 最低索引 PMA 属性与无命中默认正确 |
| CK-CMD-CLASS (L361) | assert / dut | partial | permissions | 命令类别译码与参考模型一致 |
| CK-FAULT (L362) | assert / dut | conflict | permissions | 三类违例公式与极性正确 · 224行原子条件措辞与262行及CASE-ATOMIC需统一；按独立拒绝项验证。 |
| CK-MMIO (L363) | assert / dut | partial | permissions | MMIO 等于所选可缓存位取反 |
| CK-ATOMIC (L364) | assert / dut | partial | permissions | 原子许可与原子命令违例关系正确 |
| CK-CLINT-WINDOW (L365) | cover / dut | partial | vectors | 窗口内外与 debug 组合可达 |
| CK-PRIORITY (L366) | cover / dut | partial | vectors | 重叠命中组合可达 |
| CK-COVER-BOUNDARY (L367) | cover / dut | partial | vectors | 地址与编码边界可达 |
| CK-STATELESS (L368) | assert / dut | partial | packed | 输出不依赖历史输入 |

## 局部证据与独立性复核

- [vectors](vectors/workflow_result.json) · slice · counterexample
- [permissions](permissions/workflow_result.json) · slice · verified
- [indexed](indexed/workflow_result.json) · slice · verified
- [packed](packed/workflow_result.json) · slice · verified
