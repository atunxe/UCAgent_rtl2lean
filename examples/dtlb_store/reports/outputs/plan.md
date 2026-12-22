# TLB_2 双端口输出锥

七文件合成视图，所有输入自由，clock 上升沿前采样，异步高有效 reset。首拍后比较上一拍请求；无环境假设。完整范围见 spec_reviewed.md。

<FG-CORE>

<FC-TRANSLATE>

<CK-EVENT-TRANSLATE>

复位外比较两口响应有效向量与前拍接受向量（前拍复位则空）。

<FC-PMP>

<CK-PMP>

两口 PMP 有效和地址镜像、有效命令等于前拍命令。

<FC-PERF>

<CK-PERF>

两路六位样本的高四位为零。

<FG-RECOVERY>

<FC-RECOVERY>

<CK-RESET>

复位采样点无响应。
