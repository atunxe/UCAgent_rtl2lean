无时钟复位，稳定二值输入，固定配置详见 Monitor.sv。
<FG-CORE>
<FC-FAULT>
<CK-FAULT>
Fault channel 0 equals denial of joint grant for active opcodes
Fault channel 1 equals denial of joint grant for active opcodes
Fault channel 2 equals denial of joint grant for active opcodes
<FC-CMD-DECODE>
<CK-CMD-CLASS>
Class 0 observable on PMA miss and exclusive gating
Class 1 observable on PMA miss and exclusive gating
Class 2 observable on PMA miss and exclusive gating
<FC-PMP-VERDICT>
<CK-PMP-VERDICT>
Expose PMP permission 0 under PMA grant
Expose PMP permission 1 under PMA grant
Expose PMP permission 2 under PMA grant
<FC-PMA-ATTR>
<CK-PMA-ATTR>
Expose PMA attribute 0 under PMP grant
Expose PMA attribute 1 under PMP grant
Expose PMA attribute 2 under PMP grant
<FC-MMIO>
<CK-MMIO>
Cache inverse with no-match fallback
<FC-ATOMIC>
<CK-ATOMIC>
Atomic output and faults on disabled atomic commands
<FC-PMA-MATCH>
<CK-PMA-HIT>
Zero address equal base PMA matches visible through cache and atomic
