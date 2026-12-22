# TLBFA 原规格核查计划

原文件清单唯一源 TLBFA.sv，clock 上升沿采样，reset 高异步清有效性。第 t 沿接受查找，第 t+1 沿前观察结果。综合模型不约束初态，监视器从采样到复位开始跟踪。定向子域见 checks，保留全部原义务。

<FG-API>

<FC-INPUT-CONTRACT>

<CK-API-INPUT>

环境提供沿稳定、无 X/Z 的 VPN、类别及 CSR；二值每拍输入无法测量建立保持，禁止用跨拍相等代替。全部 6 位路号合法输入，越界丢弃属于 DUT。

<FG-CORE>

<FC-BEHAVIOR>

<CK-EVENT-RESULT>

48 路比较后，匹配路下一拍命中，PPN、两组 PBMT、全部权限异常、类别按位或，miss 归零。定向检查复位后单写、跨类别与双路合并。

<CK-REFILL-VISIBLE>

重填当沿屏蔽旧路，次沿可查新值，写 touch 优先；越界 48..63 不写不屏蔽。检查同路覆盖、次拍查询及 touch。

<CK-COVER-BOUNDARY>

检查通过时覆盖路 0、47、48、重复标签多命中合并及 S1/G 类别交叉。

<FG-RECOVERY>

<FC-RECOVERY>

<CK-RECOVERY>

检查匹配 SFENCE、HFENCE 及同路写冲突后查找无命中，非匹配项保持。定向子域整空间失效。

<CK-RESET>

严格检查复位高及释放后未重填时 hit 与结果为零，空闲不豁免；预装、命中、无请求复位并释放后再查。
