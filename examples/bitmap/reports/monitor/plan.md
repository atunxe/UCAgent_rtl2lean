# Bitmap 事务监视器
clock 上升沿前。异步高复位，复位后空拍；停顿检查排除 reset 和五类 flush。只使用已发起的响应。
<FG-CORE>
<FC-RESP>
<CK-RESP-PAYLOAD>
背压时 valid 不撤销，连续有效时 ID、cf、cfs 保持。
<FG-API>
<FC-REQ-CONTRACT>
<CK-COVER-FULL>
从复位开始记录净接受数，八笔未完成后阻塞第九笔。
