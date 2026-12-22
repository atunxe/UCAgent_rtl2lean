"""Check the exposed fields of all 64 entries against the emitted RTL and packing wrapper."""

import re

from sat import root


def check_wiring():
    base = root / "pmp/sources"

    def assigns(f):
        return {
            k: re.sub(r"\s+", "", v)
            for k, v in re.findall(
                r"assign\s+(\w+)\s*=\s*(.*?);", (base / f).read_text(), re.S
            )
        }

    rtl = assigns("rtl/PMP.sv")
    top = assigns("monitors/packed/top_pack.sv")
    for k in range(64):
        bank = "pmp" if k < 32 else "pma"
        i = k % 32
        port = f"io_{bank}_{i}_"
        reg = f"{bank}Mapping_"
        fields = ["cfg_l", "2'b00"] if k < 32 else ["1'b0", "cfg_c", "cfg_atomic"]
        fields += ["cfg_a", "cfg_x", "cfg_w", "cfg_r", "addr", "mask"]
        expected = "{" + ",".join(f if "'" in f else port + f for f in fields) + "}"
        assert top[f"entry{k}"] == expected, k
        for suffix in ["addr", "mask"]:
            assert rtl[port + suffix] == reg + suffix + "_" + str(i)
        for field, bit in [
            ("l", 7),
            ("c", 6),
            ("atomic", 5),
            ("a", 3),
            ("x", 2),
            ("w", 1),
            ("r", 0),
        ]:
            if "cfg_" + field not in fields:
                continue
            b = i % 8 * 8 + bit
            sel = f"{b + 1}:{b}" if field == "a" else str(b)
            assert rtl[port + "cfg_" + field] == f"{reg}cfgMerged_{i // 8}[{sel}]", k
    print("PMP/PMA output wiring and packing checked for 64 entries")
