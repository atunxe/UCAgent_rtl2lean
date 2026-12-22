# PTWRepeaterNB
原规格 §形式化属性契约；clock 上升沿前取样，异步高复位，二值任意初态，不假设公平性。

<FG-BOUNDARY>

<FC-BOUNDARY>

<CK-COVER-BOUNDARY>

满槽、背靠背、双占用、复位释放首拍可达

<FG-CORE>

<FC-REQ-FORWARD>

<CK-REQ-ACCEPT>

入口接受后下一周期目标 valid 与载荷正确，接受后释放

<FC-RESP-FORWARD>

<CK-RESP-ACCEPT>

响应进入后下一周期 TLB valid 与全字段正确，消费后释放

<FG-RECOVERY>

<FC-RECOVERY>

<CK-COVER-FLUSH>

五路维护源与在途状态交叉可达

<CK-RESET>

复位立即 ready=1、valid=0，释放后恢复空闲
