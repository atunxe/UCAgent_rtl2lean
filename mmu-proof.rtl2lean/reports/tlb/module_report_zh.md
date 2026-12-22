# TLB 原规格审计

**counterexample** · blocked · 共 12 项

已审计批次累计 Lean 证明 14，覆盖见证 1，核验反例 1，审计错误 0。

统计按各批性质累加，同一需求可能有多条性质。局部反例需核对可达性与契约。环境责任不计证明。整模通过机械检查后仍需人工审查语义、假设及覆盖。

| 原 CK | 类型 / 责任 | 状态 | 批次 | 要求及阻塞原因 |
|---|---|---|---|---|
| CK-API-INPUT (L375) | assume / environment | conflict | full | 采样沿输入稳定且 `flush` 与请求同步 · 接口保持至采样沿依赖上游；离散序列不能证明沿内稳定。 |
| CK-API-PTW (L376) | assume / environment | conflict | full | PTW 可即时接收请求且响应可匹配 · 定向提供 ready 与匹配返回，外部接收能力和无标签响应归属待确认。 |
| CK-LOOKUP-HIT (L377) | assert / dut | conflict | full | 命中向量唯一且与参考表项一致 · 缺 48 路全历史唯一性及各掩码/地址空间参考模型等价证明。 |
| CK-FAULT (L378) | assert / dut | conflict | access, full | 异常分类只在对应有效阶段置位 · 组合取指切片全称证明与顶层定向检查，缺全历史集成证明。 |
| CK-PREFAULT (L379) | assert / dut | conflict | full, prepare | 预故障拍 `miss` 为 0 且异常优先 · 组合分类已证；顶层寄存优先级仅定向。原文复位清预故障与无复位寄存器有差异。 |
| CK-RESP-STEER (L380) | assert / dut | conflict | full | `paddr` 与 `miss` 的驱动条件与锁存请求一致 · 顶层地址和 PBMT 为定向序列，未遍历所有页级和历史。 |
| CK-PTW-BYPASS (L381) | assert / dut | conflict | full | 旁路结果只在响应到达后 1 拍使用 · 仅验证所列响应延迟、旁路过期与重查，未穷尽返回交叠。 |
| CK-REFILL-SFENCE (L382) | assert / dut | counterexample | fence, full | 失效拍不发生回填且失效表项不再命中 · 已核验反例：hfencev rs2=1 清除匹配 VMID 的全局项，与原规格第284行仅清非全局项冲突；PLRU 与选择性清除尚未穷尽。 |
| CK-GPA (L383) | assert / dut | conflict | full | 客户物理地址只在待获取标志匹配时有效 · 两阶段叶子定向；待获取匹配、假/非叶、饱和清除尚未穷尽。 |
| CK-RECOVERY (L384) | assert / dut | conflict | full | `flush`/`reset` 后无对应响应或 PTW 请求 · 取消和复位为定向序列；未证明任意在途组合及迟到响应隔离。 |
| CK-COVER-BOUNDARY (L385) | cover / dut | conflict | full | 等待与边界分箱可达 · 定向序列使用外部读回判定容量，未直接采集全部内部有效位及所有等待交叉。 |
| CK-COVER-CONFIG (L386) | cover / dut | conflict | full | 模式与阶段编码交叉可达 · 模式组合定向检查观察次拍 PTW 编码，非接受沿内部信号的原生 cover。 |

## 时钟结构检查

[no_clock_obstacle_detected](clock_check/clocks.json) · 非主时钟正沿域 0，锁存器 0

## 局部证据与独立性复核

- [full](full/workflow_result.json) · full · open_or_bounded
- [fence](fence/workflow_result.json) · slice · counterexample
- [access](access/workflow_result.json) · slice · verified
- [prepare](prepare/workflow_result.json) · slice · verified
