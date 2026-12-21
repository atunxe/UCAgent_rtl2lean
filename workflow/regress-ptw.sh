#!/usr/bin/env bash
set -euo pipefail
workflow=$(realpath -- "${1:-$HOME/.local/bin/rtl2lean-workflow}")
cd "$HOME/projects/rtl2lean-verify/ptw"
work=$(mktemp -d -- "$PWD/build/packed/ptw-regression.XXXXXXXX")
printf 'Regression reports in %s\n' "$work"
invoke() {
    local rc=0 want=$1
    shift
    "$workflow" "$@" || rc=$?
    if (( rc != want )); then
        printf 'Expected exit %d, got %d\n' "$want" "$rc" >&2
        exit 2
    fi
}
invoke 0 native convert --top top_ptw --clock clock -D SYNTHESIS --expect-properties 10 \
    -f config_packed.txt --out "$work/model"
settings=(--model "$work/model" --plan plan_functions.md --lock "$work/model.lock.json")
invoke 0 lock-model "${settings[@]}"
python3 - "$work" <<'PY'
from pathlib import Path
import json
import sys

work = Path(sys.argv[1])
rows = json.loads(Path("config_evidence.json").read_text())
for row in rows:
    row["file"] = str(Path(row["file"]).resolve())
def save(name, rows):
    (work / name).write_text(json.dumps(rows), encoding="utf-8")
save("missing_capture.json", [e for e in rows if e["property"] != "goal_capture"])
save("wrong_scope.json", [
    dict(e, property=None) if e["property"] == "goal_capture" else e for e in rows
])
bad = work / "proof_capture.lean"
bad.write_text("this is not a Lean declaration\n", encoding="utf-8")
save("bad_compile.json", [
    dict(e, file=str(bad)) if e["property"] == "goal_capture" else e for e in rows
])
PY
invoke 0 verify-locked "${settings[@]}" --inventory config_evidence.json --out "$work/complete"
invoke 3 verify-locked "${settings[@]}" --inventory "$work/missing_capture.json" --out "$work/open"
invoke 2 verify-locked "${settings[@]}" --inventory "$work/wrong_scope.json" --out "$work/wrong-scope"
invoke 2 verify-locked "${settings[@]}" --inventory "$work/bad_compile.json" --out "$work/bad-compile"
invoke 0 register-bridge --model "$work/model" --signal dut.source \
    --signal dut.req_s2xlate --signal dut.idle --out "$work/bridge"
# Mutate a separate validation wrapper, leaving both the PTW and the baseline wrapper untouched.
cp -- checks/top_packed.sv "$work/wrapper.sv"
mapfile -t rtl < config_packed.txt
invoke 0 native convert --top top_ptw --clock clock -D SYNTHESIS --expect-properties 10 \
    --out "$work/drift-model" "${rtl[0]}" "$work/wrapper.sv"
drift=(--model "$work/drift-model" --plan plan_functions.md --lock "$work/drift.lock.json")
invoke 0 lock-model "${drift[@]}"
printf '\n// regression changes the source digest\n' >> "$work/wrapper.sv"
invoke 2 verify-locked "${drift[@]}" --inventory config_evidence.json --out "$work/drift"
python3 - "$work" <<'PY'
from pathlib import Path
import json
import sys

work = Path(sys.argv[1])
get = lambda sub, name="workflow_result.json": json.loads((work / sub / name).read_text())
positive = get("complete")
assert positive["outcome"] == "verified"
assert {k: positive["native_summary"][k] for k in ("proven", "covered", "unresolved")} == {
    "proven": 6, "covered": 4, "unresolved": 0}
assert get("open")["outcome"] == "open_or_bounded"
analysis = get("open", "diagnosis.json")
assert analysis["advisory_only"] and len(analysis["targets"]) == 1
assert [j["result"] for j in analysis["targets"][0]["jobs"]] == ["sat", "unsat", "unsat"]
assert not (work / "bad-compile" / "probes").exists()
assert not (work / "wrong-scope" / "probes").exists()
checkpoints = get("open", "result_progress.json")["checkpoints"]
assert [g["id"] for c in checkpoints if c["status"] == "open" for g in c["properties"]] == [
    "p0_goal_capture"]
wrong = get("wrong-scope")
assert (wrong["outcome"], wrong["native_exit_code"]) == ("evidence_or_mapping_audit_failed", 0)
assert {i["code"] for i in get("wrong-scope", "result_progress.json")["issues"]} == {"unexpected_evidence"}
assert get("bad-compile")["outcome"] == "lean_compilation_failed", get("bad-compile")
bridge = get("bridge", "register_map.json")
assert bridge["status"] == "lean_checked" and len(bridge["register_bits"]) == 5
assert get("drift")["outcome"] == "input_lock_failed"
assert "RTL input changed since conversion" in get("drift")["error"]
assert not (work / "drift" / "result_proof.json").exists()
print(f"PTW regression passed · {work}")
PY
