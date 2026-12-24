"""Regression checks for automatic module reports and saved audits."""

import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from locked_verify import VERSION
from report_html import export
from spec_audit import check_spec_lock, evaluate, write_results


class Reports(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.data = {
            "top": "D",
            "spec": str(self.root / "doc.md"),
            "blockers": {},
            "rows": {
                "CK-X": {"kind": "assert", "owner": "dut", "line": 1, "requirement": "a < b & </script>"}
            },
            "batches": {"a": {"scope": "full", "links": {"path": "CK-X"}}},
        }

    def run_audit(self, code, properties):
        out = self.root / str(code)
        (out / "a").mkdir(parents=True)
        counts = {}
        for p in properties:
            counts[p["status"]] = counts.get(p["status"], 0) + 1
        progress = {"checkpoints": [{"path": "path", "status": "resolved", "properties": properties}]}
        outcome = {"outcome": "test", "exit_code": code, "native_summary": counts}
        (out / "a/result_proof.json").write_text(json.dumps({"summary": counts, "properties": properties}))
        result = evaluate(self.data, {"a": (outcome, progress)})
        self.assertEqual(write_results(out, result), code)
        self.assertEqual(json.loads((out / "module_result.json").read_text()), result)
        return out / "report/report_final.html"

    def test_outcomes_isolated(self):
        for rc, status in [(0, "proven"), (1, "counterexample"), (2, "proven"), (3, "unresolved")]:
            path = self.run_audit(rc, [{"id": "prop", "kind": "assert", "status": status}])
            html = path.read_text()
            self.assertIn("a &lt; b &amp; &lt;/script&gt;", html)
            self.assertIn(["ready_for_review", "counterexample", "audit_error", "incomplete"][rc], html)
            self.assertIn(["100.00%", "0.00%", "待核对", "0.00%"][rc], html)
        self.assertEqual(len(list(self.root.glob("*/report/report_final.html"))), 4)

    def test_denominator_and_witness(self):
        props = [
            {"id": str(i), "kind": k, "status": s}
            for i, (k, s) in enumerate(
                [
                    ("custom", "proven"),
                    ("live", "bounded_proven"),
                    ("assert", "unresolved"),
                    ("cover", "covered"),
                    ("assume", "assumption"),
                    ("assert", "counterexample"),
                ]
            )
        ]
        props[-1]["witness"] = {"cycle": 7, "trace": [{"cycle": 7, "inputs": {"a<": "0x1"}}]}
        path = self.run_audit(1, props)
        html = path.read_text()
        for text in ["25.00%", "1 / 4 条", "t = 7", "inputs · a&lt;", "0x1"]:
            self.assertIn(text, html)
        folder = path.parents[1]
        (folder / "a/result_proof.json").unlink()
        self.assertEqual(export(folder), 2)
        self.assertIn("待核对", path.read_text())
        self.assertNotIn("25.00%", path.read_text())

    def test_zero_targets_and_export_failure(self):
        path = self.run_audit(3, [{"id": "c", "kind": "cover", "status": "covered"}])
        self.assertIn('class="rate">—', path.read_text())
        with patch("report_html.export", side_effect=OSError("I/O failure")):
            self.assertFalse(
                self.run_audit(1, [{"id": "p", "kind": "assert", "status": "counterexample"}]).exists()
            )

    def test_spec_lock_compatibility(self):
        old = {"schema": 1, "workflow_version": "1.4.0", "hashes": {"a": "original"}}
        current = dict(old, workflow_version=VERSION)
        check_spec_lock(old, current)
        self.assertEqual(old["workflow_version"], "1.4.0")
        for bad in [dict(old, hashes={"a": "changed"}), dict(old, workflow_version="unknown")]:
            with self.assertRaises(ValueError):
                check_spec_lock(bad, current)
