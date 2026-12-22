# L2TLB 出口及 WFI 时序切片

clock 上升沿前观察，reset 高时取消保持历史。仲裁后的地址、ID、valid、flush、16 个 waiting 位均为自由输入；不假设内部可达。DelayN_8 初值任意。全规格另由原文锁定。

<FG-CORE>

<FC-MEMORY>

<CK-MEM-REQ-FORMAT>

有效 A 地址必须 64 字节对齐，source 保留选中 ID。另查正文严格背压保持（含门控），覆盖持续提供同一请求下 WFI 撤销及恢复。源头合法性另需 walker 证明。

<FG-RECOVERY>

<FC-FLUSH>

<CK-WFI-SAFE>

WFI 采样后一拍禁止 A；若该拍 waiting 全空，再下一拍必须 safe。两拍历史独立于未复位延迟寄存器。覆盖空闲 WFI 达到安全点。
