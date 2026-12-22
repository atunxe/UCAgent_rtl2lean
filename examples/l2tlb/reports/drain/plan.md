# 末拍回填选择切片

<FG-RECOVERY>

<FC-FLUSH>

<CK-FLUSH-DRAIN>

组合采样，无复位或输入约束。完成拍如遇 flush 或源对应的旧事务标记，禁止生成 refill_valid。正反覆盖使用同一 PTW 源。上游标记历史和下游 SRAM 写使能不在本切片。
