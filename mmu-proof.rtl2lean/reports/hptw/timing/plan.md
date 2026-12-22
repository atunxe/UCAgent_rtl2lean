# HPTW 全端口观察壳

clock 上升沿更新前；reset 异步高。所有输入自由，见证检查合法事务前缀。检查中间非叶返回后的更新拍与紧随的读取，另观测错误复位和 flush 冲突。

<FG-MEM>

<FC-MEM>

<CK-PMP-FAULT>

PMP 允许的中间层地址必须是随后请求的地址。依据 P-MEMPATH 与 OPEN-TIMING-01；区别于直接拒绝时不读。

<FG-RECOVERY>

<FC-RECOVERY>

<CK-COVER-RECOVERY>

PMP 拒绝、复位、首个缓存请求后观察到 GAF；flush 和请求同拍后的取消。
