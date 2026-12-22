# Bitmap 原顶层定向检查
来自 outputs_v2 的 17 个 CK。上升沿前采样，异步高复位，取一个零初态，复位一拍后空闲一拍。
固定输入轨迹；响应只对应已握手请求。配置改变的压力向量单列，超出 BMA 稳定环境。无公平性结论。
CK-COVER-FULL 由 monitor_plan.md 的独立接口计数器覆盖，严格保持失败也见该批。组合全称性质见 select_plan.md。
<FG-API>
<FC-CONFIG>
<CK-CFG-BMA>
配置实时性：3 组有限输入，见 checks/check_full.py。
<FC-PMP>
<CK-PMP-FAULT>
访问错误写回：4 组有限输入，见 checks/check_full.py。
<FC-REQ-CONTRACT>
<CK-REQ-READY>
ready 与空闲槽一致：1 组有限输入，见 checks/check_full.py。
<CK-REQ-ACCEPT>
接受字段正确：8 组有限输入，见 checks/check_full.py。
<FG-CORE>
<FC-CACHE>
<CK-CACHE-HIT>
命中形成结果：1 组有限输入，见 checks/check_full.py。
<CK-CACHE-MISS>
未命中转入内存读：1 组有限输入，见 checks/check_full.py。
<FC-DUP>
<CK-DUP-MERGE>
合并共享一次读：3 组有限输入，见 checks/check_full.py。
<FC-MEM>
<CK-MEM-ADDR-ID>
地址与编号正确：16 组有限输入，见 checks/check_full.py。
<CK-MEM-RESP-DATA>
数据提取正确：8 组有限输入，见 checks/check_full.py。
<FC-RESP>
<CK-RESP-ORDER>
输出顺序：1 组有限输入，见 checks/check_full.py。
<CK-RESP-PAYLOAD>
背压保持：1 组有限输入，见 checks/check_full.py。
<CK-REFILL>
refill 与未命中一致：9 组有限输入，见 checks/check_full.py。
<FC-WAKEUP>
<CK-WAKEUP-QUALIFY>
唤醒资格：4 组有限输入，见 checks/check_full.py。
<CK-WAKEUP-HOLD>
唤醒保持与结果抑制：2 组有限输入，见 checks/check_full.py。
<FG-RECOVERY>
<FC-RECOVERY>
<CK-FLUSH-CLEAR>
flush 清理：27 组有限输入，见 checks/check_full.py。
<CK-RESET-CLEAR>
复位清理：11 组有限输入，见 checks/check_full.py。
