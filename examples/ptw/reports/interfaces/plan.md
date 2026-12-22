# PTW 综合视图接口一致性子目标
上升沿前 settle，任意状态、任意输入，包含复位、空闲、flush，无环境限制。仅证明跨端口一致性，事务历史和完整 CK 另审。

<FG-CORE>

<FC-PMP>

<CK-PMP>

PMP 与内存读取地址逐位相同。拒绝置位另查。

<FC-REFILL>

<CK-REFILL>

响应与 refill 来源、翻译模式相同。历史 VPN、层级另查。

<FC-LLPTW>

<CK-LLPTW>

交接请求与 refill 的 VPN、来源、翻译模式相同。交接条件另查。
