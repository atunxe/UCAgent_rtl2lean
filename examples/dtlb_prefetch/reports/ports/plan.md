# ports

Rising edge before update; unconstrained sampled inputs. Active high asynchronous reset; reset history sampled at clock boundaries. No table validity claim.

<FG-CORE>

<FC-RESP-CONTRACT>

<CK-RESP-VALID>

Each lane returns exactly the preceding sampled request outside reset.

<FC-RESET>

<CK-RESET>

Reset clears all response valid bits including the first released sample.

<FC-PMP>

<CK-PMP>

PMP tracks all response addresses and valids and the two-edge delayed mode.
