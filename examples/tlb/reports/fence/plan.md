# HFENCE.VVMA 定向失效集合
<FG-CORE>
<FC-REFILL>
<CK-REFILL-SFENCE>
按原规格 284、286 行严格解释 hfencev 仅清非全局项。固定双阶段页、VMID=0，clock 上升沿，0 拍复位，3 请求、4 未命中、5 回填、6 旁路、7 存储命中并给出 hfencev、9 生效、10 请求、11 复查。对照无失效。只对已经实际命中的全局项断言保留。PTW ready 恒高。
