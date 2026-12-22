# 预取握手历史

<FG-RECOVERY>

<FC-CONFIG>

<CK-PREFETCH-HISTORY>

上升沿采样，reset 或内部 flush 清空参考历史，输入及下游 ready 自由。每次有效接受的下一行不得重复前四次接受的行。覆盖四个不同的行均被接受。只验证 L2TlbPrefetch，需另核对上游可达性。
