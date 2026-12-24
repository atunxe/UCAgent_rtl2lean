import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

import locked_verify as lv
import migrate


class Compatibility(unittest.TestCase):
    def setUp(self):
        root = TemporaryDirectory()
        self.addCleanup(root.cleanup)
        self.root = Path(root.name)
        self.decl = self.root / "LeanGoals.lean"
        self.decl.write_text("import Verification\n")
        self.proof = self.root / "P.lean"
        self.proof.write_text("import LeanGoals\n")
        self.snap = {"model_sha256": {"LeanGoals.lean": lv.sha(self.decl)}}
        self.entry = {"file": str(self.proof), "property_id": "lean_goal_sample"}
        self.old = self.root / "older/LeanGoals.lean"
        self.old.parent.mkdir()
        self.old.write_bytes(self.decl.read_bytes())
        self.declaration = {"file": str(self.old), "property_id": None}

    def test_goal_path_rebound_by_hash_only(self):
        inventory = [self.declaration, self.entry]
        proofs, goal = lv.proof_inputs(self.root, inventory, self.snap)
        self.assertEqual(proofs, [self.entry])
        self.assertEqual(goal, self.decl)
        self.assertEqual(len(inventory), 2)
        self.old.write_text("changed")
        with self.assertRaises(ValueError):
            lv.proof_inputs(self.root, inventory, self.snap)

    def test_require_non_goal_proof(self):
        with self.assertRaises(ValueError):
            lv.proof_inputs(self.root, [self.declaration], self.snap)
        with self.assertRaises(ValueError):
            lv.proof_inputs(self.root, [dict(self.declaration, property_id="x"), self.entry], self.snap)

    def test_auto_loaded_declaration_audited(self):
        data = lv.evidence_snapshot(self.proof, [self.entry], self.root, self.snap)
        self.assertEqual(set(data["proofs"]), {str(self.proof), str(self.decl)})
        self.assertEqual(len(data["listed_inputs"]), 1)

    def test_word_ir_is_additive_only(self):
        base = {"top": "q", "registers": [{"bit": 10}], "gates": []}
        extra = dict(base, word_ir={"version": 1})
        migrate.check_ir(base, extra)
        for altered in [dict(extra, gates=[1]), dict(extra, registers=[]), dict(extra, top="x")]:
            with self.assertRaises(ValueError):
                migrate.check_ir(base, altered)
        with self.assertRaises(ValueError):
            migrate.check_ir(extra, base)

    def test_reject_wrong_toolchain(self):
        (self.root / "lean-toolchain").write_text("leanprover/lean4:v4.19.0\n")
        with self.assertRaisesRegex(ValueError, "migrate-model"):
            lv.check_toolchain(self.root, {"tools": {"lean": lv.TOOLCHAIN}})

    def archived(self):
        files = self.snap["model_sha256"].copy()
        for name in ("manifest.json", "model.ir.json"):
            path = self.root / name
            path.write_text("{}")
            files[name] = lv.sha(path)
        return {
            "schema": 1,
            "workflow_version": "1.5.0",
            "project": str(self.root),
            "plan": {"path": str(self.proof), "sha256": lv.sha(self.proof)},
            "tools_at_lock": {"native_source": lv.SOURCE},
            "sources": [str(self.old)],
            "input_sha256": {str(self.old): lv.sha(self.old)},
            "include_sha256": {},
            "model_sha256": files,
        }

    def test_archived_model_and_rtl_drift(self):
        a = self.archived()
        self.assertEqual(migrate.validate(a), self.root)
        for p in [self.old, self.decl, self.proof, self.root / "model.ir.json"]:
            previous = p.read_bytes()
            p.write_text("drift")
            with self.assertRaisesRegex(ValueError, "archived input changed"):
                migrate.validate(a)
            p.write_bytes(previous)

    def test_version_marker_does_not_ignore_native_drift(self):
        for v in ("1.5.0", "1.5.1"):
            a = {"schema": 1, "workflow_version": v, "tools_at_lock": {"native_source": "old"}}
            with self.assertRaisesRegex(ValueError, "native_source"):
                lv.check_snapshot(
                    a, dict(a, workflow_version=lv.VERSION, tools_at_lock={"native_source": lv.SOURCE})
                )

    def test_reject_missing_ir_digest_and_unlocked_goal(self):
        for name in ("model.ir.json", "manifest.json", "LeanGoals.lean"):
            lock = self.archived()
            del lock["model_sha256"][name]
            with self.subTest(name=name), self.assertRaises(ValueError):
                migrate.validate(lock)

    def test_ir_distinguishes_missing_and_null_fields(self):
        for a, b in [({}, {"gates": None}), ({"word_ir": None}, {})]:
            with self.assertRaises(ValueError):
                migrate.check_ir(a, b)

    def test_reject_unknown_native_revision(self):
        lock = self.archived()
        lock["tools_at_lock"]["native_source"] = "unknown"
        with self.assertRaisesRegex(ValueError, "unknown model"):
            migrate.validate(lock)
