"""Check the regression outputs without changing any input or accepting new evidence."""
from collections import Counter
import json
from pathlib import Path
import sys

root = Path(sys.argv[1])


def get(tag, name="workflow_result.json"):
    return json.loads((root / tag / name).read_text())


for tag, cycle in (("tlbfa-cex", 4), ("ptwfilter-cex", 7)):
    assert get(tag)["exit_code"] == 1
    diag = get(tag, "diagnosis.json")
    assert [t["cycle"] for t in diag["targets"] if t["status"] == "counterexample"] == [cycle]
    assert not (root / tag / "probes").exists()

assert get("tlbfa-fixed")["native_summary"]["proven"] == 4
assert get("tlbfa-fixed")["exit_code"] == 0
assert get("ptwfilter-cex")["native_summary"]["unresolved"] == 12
assert get("open10")["exit_code"] == 3
d = get("open10", "diagnosis.json")
assert d["advisory_only"] and len(d["targets"]) == 10
assert any(len(item["additional_targets"]) == 10 for item in d["candidate_inventories"])
assert Counter((t["jobs"][-1]["phase"], t["jobs"][-1]["result"]) for t in d["targets"]) == {
    ("comb", "unsat"): 2, ("step", "unsat"): 7, ("induction", "sat"): 1}
for t in d["targets"]:
    for job in t["jobs"]:
        assert (root / "open10" / job["cnf"]).is_file()
        if job["result"] == "unsat":
            assert (root / "open10" / job["candidate_lrat"]).stat().st_size > 0

done = get("complete")
assert done["exit_code"] == done["native_exit_code"] == 0
assert done["native_summary"] == dict(assumption=2, bounded_proven=0, counterexample=0,
                                      covered=15, proven=15, unresolved=0)
summary = get("complete", "result_progress.json")["summary"]
assert summary["mapped"] == summary["planned"] == 18
assert summary["resolved"] == summary["goal_checkpoints"] == 17
assert summary["environment_only"] == 1
bridge = get("bridge", "register_map.json")
assert bridge["status"] == "lean_checked" and len(bridge["register_bits"]) == 12
replay = get("replay", "replay-report.json")
assert replay["outcome"] == "matched" and len(replay["cases"]) == 30
assert all(c["status"] == "matched" for c in replay["cases"])
print("MMU regression checks passed", root)
