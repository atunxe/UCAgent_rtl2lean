# HPTW 原规格审计

**counterexample** · blocked · 共 13 项

已审计批次累计 Lean 证明 15，覆盖见证 3，核验反例 2，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-API-INPUT (L393) | assume / environment | conflict | original | 请求、PMP、内存、位图和 way_info 在采样拍稳定；响应最终返回 · 输入稳定、响应唯一与最终返回未获系统级保证；未作为假设施加。 |
| CK-ACCEPT (L394) | assert / dut | conflict | original | 接受后下一拍 `req.ready=0`，响应 tag/id/level 对应本请求 · 仅定向事务与同拍身份关系；接受与 flush 同拍时下一拍仍 ready，严格表述需裁定。 |
| CK-WALK-ADDR (L395) | assert / dut | conflict | original | PTE 地址、层级、命中提示和页错误与参考模型一致 · 尚无全 PTE 参考等价证明；中间级 PMP 跨拍错址。 |
| CK-MEM-HS (L396) | assert / dut | counterexample | original, stall | `mem.req.valid` 在 ready 前保持，地址稳定，mask 抑制，响应只消费一次 · 背压期间升 mask 撤销 valid；单次消费未全证。 |
| CK-PMP-FAULT (L397) | assert / dut | counterexample | original, timing | PMP 拒绝拍不发出内存请求，最终 GAF 且 GPF=0 · 中间层授权地址 0x2008，实读 0x2010；直接拒绝仅定向检查。 |
| CK-BITMAP (L398) | assert / dut | conflict | original | 位图请求字段正确，`cf` 在位图使能时产生 GAF · 未对所有载荷、背压时长、way 和异常优先级证明。 |
| CK-JMP (L399) | assert / dut | conflict | original | 缓存 PTE 路径无内存请求，选择/层级正确 · 拒绝后复位首笔旁路可继承 GAF，所有缓存编码未全证。 |
| CK-RESP (L400) | assert / dut | conflict | original | 响应在消费前保持，GAF/GPF 互斥，GAF 清零 PPN/PBMT/权限 · 未对任意等待、取消及全部响应字段证明。 |
| CK-FLUSH (L401) | assert / dut | conflict | original | flush 后下一拍可接受，旧事务无后续请求或响应 · 未证明所有延迟旧返回与新请求交错。 |
| CK-RESET (L402) | assert / dut | conflict | original | reset 期间/释放后 `req.ready=1`、`resp.valid=0` · accessFault 无异步复位；首笔旁路继承错误已命中，任意初态未全证。 |
| CK-COVER-BOUNDARY (L403) | cover / dut | conflict | original, stall | 层级 3/0、超级页、mask、背压、响应等待可达 · 等待已命中，严格保持失败，边界验收未闭合。 |
| CK-COVER-CONFIG (L404) | cover / dut | conflict | original | mode9、l3Hit、BME/CMODE、mPBMTE、fromSP 分箱可达 · 64 组合定向样例，尚未核对全部配置对应的结果编码。 |
| CK-COVER-RECOVERY (L405) | cover / dut | conflict | original, timing | flush 各阶段、reset、PMP/位图失败恢复可达 · 首笔旁路继承错误，恢复分箱尚未全部通过。 |

## 时钟结构检查

[no_clock_obstacle_detected](clock_check/clocks.json) · 非主时钟正沿域 0，锁存器 0

## 局部证据与独立性复核

- [original](original/workflow_result.json) · full · open_or_bounded
- [stall](stall/workflow_result.json) · slice · counterexample
- [timing](timing/workflow_result.json) · slice · counterexample
