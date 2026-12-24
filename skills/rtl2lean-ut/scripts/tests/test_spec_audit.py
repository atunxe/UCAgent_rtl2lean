"""Run alongside test_locked_workflow under the pinned Python environment."""

import json
import tempfile
import unittest
from pathlib import Path

from locked_verify import require_fixed
from mmu_checks import RESP, SECTOR, WFI, A, D, domains, score
from spec_audit import echo_warnings, evaluate, parse_spec, snapshot


class Scope(unittest.TestCase):
    def case(
        self,
        scope="full",
        status="proven",
        kind="assert",
        owner="dut",
        code=0,
        extra=False,
        warning=False,
        simulation=(),
        clock=None,
        untagged=False,
    ):
        rows = {"CK-X": {"kind": kind, "owner": owner}}
        if extra:
            rows["CK-Y"] = {"kind": "assert", "owner": "dut"}
        data = {
            "top": "u",
            "spec": "doc",
            "rows": rows,
            "blockers": {},
            "batches": {"a": {"scope": scope, "links": {"path": "CK-X"}}},
        }
        prop = {"id": "x", "status": status, "kind": "cover" if status == "covered" else "assert"}
        prog = {
            "checkpoints": [{"path": "path", "status": "resolved", "properties": [prop]}],
            "environment": [{"checkpoint": None}] if untagged else [],
            "review_warnings": ["echo"] if warning else [],
        }
        outcome = {"exit_code": code, "outcome": "local", "native_summary": {status: 1}}
        return evaluate(data, {"a": (outcome, prog)}, simulation, clock)

    def test_never_auto_signoff(self):
        self.assertEqual(self.case()["module_signoff"], "manual_review_required")
        for kwargs in (
            {"scope": "slice"},
            {"scope": "cone"},
            {"extra": True},
            {"warning": True},
            {"status": "covered"},
            {"kind": "cover"},
            {"owner": "review"},
            {"status": "assumption"},
            {"kind": "live"},
            {"untagged": True},
            {"simulation": [{"exit_code": 1}]},
            {"clock": {"exit_code": 3}},
        ):
            with self.subTest(kwargs=kwargs):
                self.assertEqual(self.case(**kwargs)["exit_code"], 3)

    def test_conflict_in_environment_or_cover(self):
        for kind in ("cover", "assume"):
            r = self.case(kind=kind, scope="slice", code=1, status="counterexample")
            self.assertEqual(r["rows"]["CK-X"]["status"], "counterexample")
            self.assertEqual(r["exit_code"], 1)
        self.assertEqual(self.case(code=2)["exit_code"], 2)

    def test_original_and_drift(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            doc, config, rtl = root / "spec.md", root / "config.json", root / "u.sv"
            row = "| CK-X | Assert | stable |\n"
            doc.write_text(row)
            rtl.write_text("module u; endmodule")
            (root / "filelist.f").write_text("u.sv\n")
            cfg = {"spec": doc.name, "filelist": "filelist.f", "top": "u", "batches": []}
            config.write_text(json.dumps(cfg))
            before = snapshot(config)
            self.assertEqual(evaluate(before, {})["exit_code"], 3)
            rtl.write_text("// edited\nmodule u; endmodule")
            with self.assertRaises(ValueError):
                require_fixed(before, snapshot(config))
            config.write_text(json.dumps(dict(cfg, owners={"CK-X": "environment"})))
            with self.assertRaises(ValueError):
                snapshot(config)
            for bad in (row + row, row + "| P1 | FC-Z | CK-LOST | Seq |\n", ""):
                doc.write_text(bad)
                with self.assertRaises(ValueError):
                    parse_spec(doc)

    def test_echo(self):
        with tempfile.TemporaryDirectory() as directory:
            p = Path(directory) / "x.sv"
            p.write_text("wire x = a & ~(b);\nassert (x == (a & ~b));\nassert (x == ref_q);")
            self.assertEqual(len(echo_warnings({"sources": [str(p)]})), 1)

    def test_clock(self):
        def cell(bit, edge):
            return {"type": "$dff", "connections": {"CLK": [bit]}, "parameters": {"CLK_POLARITY": edge}}

        for bit, edge, code in [(2, "1", 0), (2, "0", 3), (3, "1", 3)]:
            module = {
                "ports": {"clk": {"direction": "input", "bits": [2]}},
                "cells": {"ff": cell(bit, edge)},
                "netnames": {},
            }
            self.assertEqual(domains(module, "clk")["exit_code"], code)


class Trace(unittest.TestCase):
    def setUp(self):
        self.ports = {
            "input": {
                k: [0, 4]
                for k in (
                    "reset",
                    A + "_ready",
                    RESP + "_ready",
                    D + "_valid",
                    D + "_bits_size",
                    D + "_bits_opcode",
                    D + "_bits_source",
                )
            },
            "output": {
                k: [0, 8]
                for k in (
                    A + "_valid",
                    A + "_bits_source",
                    A + "_bits_address",
                    RESP + "_valid",
                    RESP + "_bits_tag",
                    "refill_valid",
                    "flush",
                    WFI,
                )
            },
        }
        self.ports["input"][D + "_bits_data"] = [0, 256]
        self.ports["output"][SECTOR] = [0, 512]
        self.beat = {D + "_valid": 1, D + "_bits_size": 6, D + "_bits_opcode": 1, D + "_bits_data": 7}
        self.rows = [
            [0, {A + "_ready": 1}, {A + "_valid": 1}],
            [1, self.beat, {}],
            [2, {**self.beat, D + "_bits_data": 8}, {"refill_valid": 1, SECTOR: (8 << 256) + 7}],
        ]

    def test_both_beats(self):
        self.rows[-1][2][WFI] = 1
        self.assertEqual(score(self.rows, self.ports)["events"]["fresh_assembled"], 1)
        self.rows[-1][2][SECTOR] = (7 << 256) + 8
        self.assertEqual(score(self.rows, self.ports)["issues"][0]["rule"], "missing_or_corrupt_refill")

    def test_flush_on_last_beat(self):
        self.rows[-1][2]["flush"] = 1
        self.assertEqual(score(self.rows, self.ports)["issues"][0]["rule"], "stale_refill")
        self.rows[-1][2]["refill_valid"] = 0
        self.assertEqual(score(self.rows, self.ports)["events"]["stale_suppressed"], 1)

    def test_stall_and_gate(self):
        self.rows[0][1].clear()
        self.rows[1][2][WFI] = 1
        r = score(self.rows, self.ports)
        self.assertTrue(r["issues"][0]["gate_active"])
        self.assertEqual(r["issues"][1]["rule"], "d_order_source_or_format")
        self.assertNotIn("accepted", r["events"])

    def test_response_and_missing_frame(self):
        self.rows[0][2].update({RESP + "_valid": 1, RESP + "_bits_tag": 9})
        self.rows[1][2][RESP + "_valid"] = 1
        self.assertEqual(score(self.rows, self.ports)["issues"][0]["changes"][RESP + "_bits_tag"], [9, 0])
        with self.assertRaises(ValueError):
            score(self.rows[1:], self.ports)
