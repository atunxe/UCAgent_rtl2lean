"""Run with the pinned start.sh python -m unittest discover -s tests."""

import unittest
from itertools import product
from pathlib import Path

from cone_probe import Cone
from locked_verify import VERSION, check_snapshot, ck
from workflow_audit import audit


class Mapping(unittest.TestCase):
    env = "FG-A/FC-B/CK-ENV"
    goal = "FG-A/FC-B/CK-CHECK"

    def run_case(
        self,
        status="proven",
        env="assumption",
        mixed=False,
        extra=False,
        only=False,
        bad_hash=False,
        kind="assume",
        code=0,
    ):
        rows = [
            {"id": "e", "kind": kind, "description": f"[{self.env}] protocol", "status": env, "evidence": []}
        ]
        plan = {self.env: 1}
        if not only:
            tag = self.env if mixed else self.goal
            plan[tag] = 2
            rows.append(
                {
                    "id": "a",
                    "kind": "assert",
                    "description": f"[{tag}] check",
                    "status": status,
                    "evidence": [],
                }
            )
        if extra:
            plan["FG-A/FC-B/CK-OTHER"] = 3
        contract = {
            "project": "/example",
            "top": "D",
            "timebase": "rising_edge",
            "clock": "clk",
            "properties": rows,
        }
        report = {
            "properties": rows,
            "exit_code": code,
            "diagnostics": [],
            "proof_compilation": [],
            "proof_sources": [],
        }
        evidence = {"proofs": {"wrong": "file"} if bad_hash else {}}
        return audit(ck, contract, Path("plan"), plan, [], report, evidence)

    def test_environment(self):
        for kind in ("assume", "fair"):
            d = self.run_case(kind=kind)
            self.assertEqual(d["exit_code"], 0)
            self.assertEqual(d["summary"]["mapped"], 2)
            self.assertEqual(d["summary"]["resolved"], 1)
            self.assertEqual(d["checkpoints"][0]["status"], "environment")

    def test_mixed(self):
        for status, want in (("proven", 0), ("bounded_proven", 3), ("unresolved", 3)):
            d = self.run_case(status, mixed=True)
            self.assertEqual(d["exit_code"], want)
            self.assertEqual(d["summary"]["environment_only"], 0)
        self.assertEqual(self.run_case("counterexample", mixed=True, code=1)["exit_code"], 1)

    def test_guards(self):
        self.assertEqual(self.run_case(extra=True)["exit_code"], 3)
        self.assertEqual(self.run_case(only=True)["exit_code"], 2)
        self.assertEqual(self.run_case(env="proven")["exit_code"], 2)
        self.assertEqual(self.run_case(bad_hash=True)["exit_code"], 2)
        self.assertEqual(self.run_case(code=2)["exit_code"], 2)
        self.assertEqual(self.run_case(code=3)["exit_code"], 3)

    def test_old_lock(self):
        lock = {"schema": 1, "workflow_version": "1.2.0", "model_sha256": {"test": "original"}}
        actual = dict(lock, workflow_version=VERSION)
        check_snapshot(dict(lock, workflow_version="1.4.0"), actual)
        check_snapshot(dict(lock, workflow_version="1.3.0"), actual)
        check_snapshot(lock, actual)
        with self.assertRaises(ValueError):
            check_snapshot(lock, dict(actual, model_sha256={"test": "changed"}))
        with self.assertRaises(ValueError):
            check_snapshot(dict(lock, workflow_version="unknown"), actual)


class Projection(unittest.TestCase):
    def sat(self, cone, phase):
        clauses, _ = cone.query("a", phase)
        ids = sorted({abs(lit) for clause in clauses for lit in clause})
        for values in product([0, 1], repeat=len(ids)):
            env = dict(zip(ids, values))
            if all(any(env[abs(lit)] == (lit > 0) for lit in clause) for clause in clauses):
                return True
        return False

    def make(self, enable="1", init=1, nxt=2):
        return Cone(
            {
                "version": 1,
                "timebase": "rising_edge",
                "inputs": [{"bits": [5]}],
                "registers": [{"bit": 2, "next": nxt, "init": init}],
                "gates": [{"bit": 3, "op": "mux", "args": [5, 2, "1"]}, {"bit": 4, "op": "not", "args": [2]}],
                "properties": [{"id": "a", "kind": "assert", "enable": enable, "condition": 3}],
            }
        )

    def test_init_and_enable(self):
        self.assertFalse(self.sat(self.make(), "base"))
        self.assertTrue(self.sat(self.make(init=None), "base"))
        self.assertFalse(self.sat(self.make(enable="0"), "comb"))
        self.assertEqual(self.make().query("a", "comb")[1]["gate_indices"], [[0]])

    def test_temporal(self):
        self.assertFalse(self.sat(self.make(nxt="1"), "step"))
        self.assertTrue(self.sat(self.make(nxt="0"), "step"))
        # Previous mux input may differ from the next one.
        self.assertTrue(self.sat(self.make(), "induction"))
        cone = self.make()
        cone.properties["a"]["condition"] = 2
        self.assertTrue(self.sat(cone, "step"))
        self.assertFalse(self.sat(cone, "induction"))


if __name__ == "__main__":
    unittest.main()
