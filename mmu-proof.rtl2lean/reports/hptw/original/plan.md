# HPTW 原规格计划

clock 上升沿更新前采样，reset 异步高；Model.step 每帧推进一次。环境义务见原文409行，不在 DUT 证明中强加。定向向量仅检查指定前缀，未证部分见 module.json。

<FG-API>

<FC-INPUT-CONTRACT>

<CK-API-INPUT>

请求、PMP、内存、位图和 way_info 在采样拍稳定；响应最终返回。Assume：req.valid 前 payload 稳定；mem/bitmap 响应最终返回；pmp/l0.way_info 在采样拍有效；req、mem、bitmap、pmp 握手与采样点；所有采样拍满足输入假设；未运行仿真时保持 OPEN-VERIFY-01。

<FC-REQUEST>

<CK-ACCEPT>

接受后下一拍 req.ready=0，响应 tag/id/level 对应本请求。Seq：req.ready&req.valid 同拍，携带不同 GVPN、提示、id、source；下一拍 req.ready=0；后续 resp 的 tag/id/level 对应本请求；接受字段与参考模型一致且无错位响应。

<FG-WALK>

<FC-WALK>

<CK-WALK-ADDR>

PTE 地址、层级、命中提示和页错误与参考模型一致。Seq：多级 PTE 链、命中提示、mode9/非 9、超级页和对齐违例；mem.req.addr、resp.level、gpf、refill.level；每级地址、层级和页错误与模型一致。

<CK-COVER-BOUNDARY>

层级 3/0、超级页、mask、背压、响应等待可达。Cover：层级 3/0、超级页对齐、mem.mask 等待、req.ready=0 等待、resp.ready=0 等待；等待条件本身被采样；边界结果在检查通过时计数；边界与等待分箱全部命中。

<FG-MEM>

<FC-MEM>

<CK-MEM-HS>

mem.req.valid 在 ready 前保持，地址稳定，mask 抑制，响应只消费一次。Assert：mem.req.valid/ready、mem.mask、mem.resp.valid；valid 保持、地址稳定、mask 抑制、单次响应消费；握手和背压断言无违例。

<CK-PMP-FAULT>

PMP 拒绝拍不发出内存请求，最终 GAF 且 GPF=0。Assert：pmp.resp_ld=1 或 pmp.resp_mmio=1；pmp 拒绝拍；无 PTE mem.req；resp.gaf=1、gpf=0、PPN/PBMT/权限清零；PMP 拒绝路径稳定产生 GAF 且不发出内存请求。

<FG-BITMAP>

<FC-BITMAP>

<CK-BITMAP>

位图请求字段正确，cf 在位图使能时产生 GAF。Seq：BME=1,CMODE=0，有效叶子 PTE；cf=0/1；bitmap.req 字段、resp.gaf、PPN/权限清理；位图请求字段和 cf 到 GAF 的关系与模型一致。

<FC-JMP>

<CK-JMP>

缓存 PTE 路径无内存请求，选择/层级正确。Seq：jmp_bitmap_check=1，fromSP=0/1，不同 gvpn[2:0] 和 hitway；无 mem.req；响应来自选中缓存 PTE；位图字段正确；缓存 PTE 选择、层级和响应编码一致。

<FG-RESP>

<FC-RESPONSE>

<CK-RESP>

响应在消费前保持，GAF/GPF 互斥，GAF 清零 PPN/PBMT/权限。Seq：正常叶子、GPF、GAF、NAPOT、不同层级与 resp.ready 延迟；resp.valid 保持、字段编码、GPF/GAF 互斥、消费一次；响应与模型一致且在消费前保持。

<FG-RECOVERY>

<FC-RECOVERY>

<CK-FLUSH>

flush 后下一拍可接受，旧事务无后续请求或响应。Seq：在 PMP/内存/位图等待和响应保持期间施加 flush；下一拍 req.ready=1；无后续请求；同拍响应按取消处理；flush 后无残留响应或请求，重新请求正确。

<CK-RESET>

reset 期间/释放后 req.ready=1、resp.valid=0。Assert：异步 reset 断言/释放；首次普通请求；首次缓存 PTE 请求；req.ready=1、resp.valid=0；普通请求清除访问错误；复位输出和首次事务符合约定；复位缺口被记录。

<CK-COVER-RECOVERY>

flush 各阶段、reset、PMP/位图失败恢复可达。Cover：flush 发生在不同等待阶段；reset；PMP/位图失败；恢复事件与在途历史交叉；恢复分箱全部命中且检查通过。

<FG-CONFIG>

<FC-CONFIG>

<CK-COVER-CONFIG>

mode9、l3Hit、BME/CMODE、mPBMTE、fromSP 分箱可达。Cover：mode9/非 9、l3Hit=0/1、BME/CMODE 组合、mPBMTE=0/1、fromSP=0/1；接受拍配置值与响应结果交叉；配置分箱全部命中。
