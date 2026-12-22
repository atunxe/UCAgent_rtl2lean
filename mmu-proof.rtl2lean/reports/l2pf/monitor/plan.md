# 原 RTL 内部观察点（附加监视器，slice）
<FG-L2PF>
环境：采样沿有效输入页号已知，沿上稳定由二态逐拍输入表示。无跨拍保持要求。$isunknown 无法转换，保留规格缺口。
<FC-BEHAVIOR>
<CK-COVER-BOUNDARY>
从复位进入背压两拍、写满四槽、输入分组回绕、有效历史去重。
<FC-RECOVERY>
<CK-FLUSH>
P-FLUSH 第 196 行：消费与 flush 重叠时指针保持且历史内容不写。
