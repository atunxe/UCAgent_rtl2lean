# 55 条 open 的源码检查

[逐条查看](../open.csv) · [SAT 结果](checks.json) · [场景可达性](activation.json) · [逐拍证据](traces/) · [仿真摘要](score.txt)

|对象|条数|检查结果|
|---|---:|---|
|[PTW](../ptw/)|21|15 条在 12 拍内触发并用 Verilator 回放。其余 6 条在 5、8 或 12 拍内未发现违反。|
|[PTWFilter](../ptwfilter/)|19|17 条原判据有界内未发现违反。2 条与候选逻辑冲突，按源码修订后 12 拍内未发现违反。|
|[TLBFA](../tlbfa/)|3|受限表项场景下，查找、写入可见性各 4 拍，失效 6 拍，未发现违反。|
|[PMP](../pmp/)|11|同一组 7,168 拍输入，对照 64 个 PMP/PMA 项。静态检查 64 项输出接线和打包。|
|[L2MQ](../l2mq/)|1|6,401 拍 FIFO 对照，包含 31 种非零冲刷组合。读写指针最大值 39，未观察到数据或握手差异。|

## 复跑方法

使用 Python 3、Yosys 0.68+post、Verilator 5.048、Icarus Verilog 14.0 和本机 C++ 构建工具。在仓库根目录执行，输出写入新的临时目录。不要使用 Python 的优化模式。运行完成代表检查程序执行成功，仍需读结果。

```bash
(cd examples/source_check && sha256sum --quiet -c SHA256SUMS)
out="$(mktemp -d)/checks"
python3 examples/source_check/run.py "$out"
diff examples/source_check/checks.json "$out/checks.json"
diff examples/source_check/activation.json "$out/activation.json"
```

脚本只在输出目录构建临时模型。对照各组件的 `sources/scala`、`sources/rtl` 和候选补丁，实际仿真输入取已发布的 RTL 或 `sources/replay/src/candidate` 中的替换文件。未重新生成整套 Chisel RTL。各组范围沿用原 monitor。CSV 中 `assertion_source` 指向原命题，`scala` 和 `rtl` 给出源码定位，`review_evidence` 列出证据。汇总表路径相对 examples，组件表路径相对组件根目录。

## 有界检查和回放

[提取脚本](sat.py) 将 43 个 SV 目标转为采样表达式，保留监视器状态、采样保护和原有环境假设。采用 SYNTHESIS、async2sync、首拍复位和后续非复位，按时钟边沿采样。基础搜索不强制未初始化位清零。另用[场景探针](activation.py)检查每条目标的相关条件，在所列深度均可触发。单个探针可达不保证所有分支均可达。PTW 全字段旁路和 TLBFA 的两条短深度检查采用已完成的界限，更深的早期搜索超时。

[检查结果](checks.json) 每行记录组路径、目标、拍数、结果。`bounded` 只说明限定深度内未发现违反，`witness` 表示找到使检查表达式为假的输入。共 43 项原判据、2 项修订判据和 45 项 PTW 对照。回放的 t0 为首个采样，`ok=0` 表示该拍违反，`assume=1` 表示满足原假设或该组没有假设。对照组还检查 `paired=1`。输入可由重跑后的 Yosys 日志与生成的测试台查看。

### PTW 的 15 条线索

在 [PageTableWalker.scala](../ptw/sources/scala/PageTableWalker.scala#L258) 与 [L2TLB.scala](../ptw/sources/scala/L2TLB.scala#L408) 之间，父级会按来源分配返回和更新 PTE。三个检查组分别考察 owner、guest、lower、bitmap、denied 五类性质。[对照代码](contrast.py) 在副本中引出观察信号，未改 DUT 的状态更新。

|实验|12 拍内触发|约束与适用范围|
|---|---:|---|
|[zero](traces/zero/)|15/15|未指定初值清零，保持原始监视器，Verilator 重放。|
|[conditional](traces/conditional/)|14/15|每个 HPTW、位图和访存返回需有未完成请求。监视器只在 sent_to_pmp 且非 mem_addr_update 时登记初次拒绝。directed 的 denied 未触发。|
|[registered](traces/registered/)|12/15|再加入父级 PTE 寄存时序。directed 的 bitmap、lower、denied 未触发。其余两组各 5 条仍触发。|

[父级寄存器](../l2tlb/sources/rtl/L2TLB.sv#L7697) 仅在 PTW 返回有效时写入，[端口](../l2tlb/sources/rtl/L2TLB.sv#L13501) 读取寄存值。因此本拍返回有效时允许下一拍 PTE 更新。该对照只模拟更新时间，未约束真实数据内容。请求配对只记录每个接口是否有在途请求，尚未覆盖完整 ID、故障组合及缓存来源合法性。优先用父级入口复查请求退休、末级交接、故障传播和位图返回。这里的线索在 open 中保留一次。

### PTWFilter 的两条修订建议

- [credit](traces/ptwfilter_monitor/goal_credit12.trace) 在 t11 计数为 7，另有 1 个已预留的入队位置，新请求应等待。[容量补丁](../ptwfilter/sources/changes/capacity.scala.patch) 要求将 do_enq 计入。新表达式名为 `credit_reserved`。
- [forward](traces/ptwfilter_monitor/goal_forward8.trace) 在 t3 冲刷时命中，t4 没有回填。[冲刷补丁](../ptwfilter/sources/changes/flush.scala.patch) 要求排除已取消的命中。新表达式名为 `forward_uncancelled`。

### 自定义命题

[逐拍对照](score.py) 按 [PMP Ref](../pmp/evidence/LeanGoals.lean#L127) 与 [L2MQ Score](../l2mq/evidence/data/LeanGoals.lean#L13) 的参考逻辑独立计算期望值。[连线检查](wiring.py) 核对各项可见位、地址和掩码。PMP 多个目标共享同一历史命题。全称量化的初态、复位组合收敛和任意长度历史仍需要 Lean 证明。
