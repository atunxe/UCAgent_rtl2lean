# Bitmap 原规格审计

**counterexample** · blocked · 共 17 项

已审计批次累计 Lean 证明 18，覆盖见证 1，核验反例 2，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-REQ-READY (L397) | assume / dut | conflict | original, selection | `req.ready` 与空闲槽存在性一致 · 任意槽状态的组合等价已在切片证明，整模仅检查从空到满。 |
| CK-REQ-ACCEPT (L398) | assert / dut | conflict | original | 接受记录字段等于输入组合 · 按可观察地址、标签和结果检查，未逐字段证明任意分配槽。 |
| CK-PMP-FAULT (L399) | assert / dut | conflict | original | 访问错误写回对应记录 · 三类访问错误及跨槽同时命中为定向场景；尚未证明所有竞争。 |
| CK-CACHE-HIT (L400) | assert / dut | conflict | original | 命中响应形成对应结果 · 八槽逆序返回为定向场景，未覆盖任意乱序和数据组合。 |
| CK-CACHE-MISS (L401) | assert / dut | conflict | original | 未命中转入内存读 · 单笔定向，未证明任意并发未命中。 |
| CK-MEM-ADDR-ID (L402) | assert / dut | conflict | original | 内存地址与编号符合公式 · 八个 ID 与两种基址为样本，未证明任意地址。 |
| CK-MEM-RESP-DATA (L403) | assert / dut | conflict | original | 响应提取符合 PPN 低位 · 八个字及字节索引为定向样本，非任意 512 位数据。 |
| CK-DUP-MERGE (L404) | assert / dut | conflict | original | 合并请求共享一次内存读 · 发出、等待、返回三种合并时机，未证明任意多路合并。 |
| CK-RESP-ORDER (L405) | assert / dut | conflict | original, selection | 结果按记录序号输出 · 组合选择器切片已证；整模按拍重选与背压保持冲突。 |
| CK-RESP-PAYLOAD (L406) | assert / dut | counterexample | monitor, original | 背压期间负载保持 · 已核验反例：第5拍唤醒阻塞导致 valid 撤销；第8拍低序号抢占导致 ID 6 变 3。均无 flush。 |
| CK-REFILL (L407) | assert / dut | conflict | original | refill 与未命中结果同拍一致 · 仅检查定向命中、未命中；PMP 错误也会伴随 refill，需明确预期。 |
| CK-WAKEUP-QUALIFY (L408) | assert / dut | conflict | original | 仅合格请求产生唤醒 · 只检查代表性属性组合及负载。 |
| CK-WAKEUP-HOLD (L409) | assert / dut | conflict | original | 未接受唤醒保持并抑制结果 · 保持与恢复为定向检查，需裁定与响应严格保持的冲突。 |
| CK-FLUSH-CLEAR (L410) | assert / dut | conflict | original | flush 后请求输出无效且记录清空 · 五类 flush 定向检查；挂起唤醒跨 flush 保留，同编号复用待核对。 |
| CK-RESET-CLEAR (L411) | assert / dut | conflict | original | 复位后全空闲且输出无效 · 只检查采样沿复位后恢复，没有任意异步相位证明。 |
| CK-CFG-BMA (L412) | assert / dut | conflict | original | 地址与 mask 随配置实时变化 · 有稳定基址样本和超出稳定约束的变化测试，未证明任意 mask 仲裁。 |
| CK-COVER-FULL (L413) | cover / dut | partial | monitor | 8 槽全占用可达 |

## 时钟结构检查

[no_clock_obstacle_detected](clock_check/clocks.json) · 非主时钟正沿域 0，锁存器 0

## 局部证据与独立性复核

- [original](original/workflow_result.json) · full · verified
- [selection](selection/workflow_result.json) · slice · verified
- [monitor](monitor/workflow_result.json) · slice · counterexample
