# 原 DUT 背压切片

clock 上升沿更新前采样，reset 高有效。普通零地址请求，PMP 允许，无返回前缀，其余绑定见 top_stall.sv。

<FG-MEM>

<FC-MEM>

<CK-MEM-HS>

未取消的等待请求下拍必须保持 valid 和地址，包括 mask 突变。

<FG-WALK>

<FC-WALK>

<CK-COVER-BOUNDARY>

背压遇掩码撤销后恢复并握手。
