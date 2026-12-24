#!/usr/bin/env bash
set -euo pipefail
src=$(cd -- "$(dirname -- "$0")" && pwd -P)
wf="$src/../../scripts/rtl2lean-locked"
work=$(mktemp -d "${TMPDIR:-/tmp}/rtl2lean-mask.XXXXXXXX")
printf 'Example results: %s\n' "$work"
cp -- "$src"/{Example.sv,filelist.f,plan.md,spec.md,module.json,evidence.json,proof.lean} "$work/"
cd "$work"
bash "$wf" clock-preflight --top Example --clock clock --filelist filelist.f --out clocks
bash "$wf" native convert --clock clock --top Example -f filelist.f --out model --expect-properties 1
bash "$wf" lock-model --model model --plan plan.md --lock model.lock.json
bash "$wf" lock-spec --config module.json --lock spec.lock.json
bash "$wf" verify-spec --lock spec.lock.json --out audit
python3 - <<'PY'
import json
from pathlib import Path
result = json.loads(Path("audit/module_result.json").read_text())
if result["outcome"] != "ready_for_review" or result["native_counts"]["proven"] != 1:
    raise SystemExit("Unexpected full-model result")
config = json.loads(Path("module.json").read_text())
config["batches"][0]["scope"] = "slice"
Path("slice.json").write_text(json.dumps(config))
PY
bash "$wf" lock-spec --config slice.json --lock slice.lock.json
rc=0
bash "$wf" verify-spec --lock slice.lock.json --out sliced || rc=$?
if [[ $rc != 3 ]]; then
    printf 'Expected incomplete slice (exit 3), received %s\n' "$rc" >&2
    exit 1
fi
for audit in audit sliced; do
    test -s "$audit/report/report_final.html"
    grep -q '100.00%' "$audit/report/report_final.html"
done
grep -q ready_for_review audit/report/report_final.html
grep -q incomplete sliced/report/report_final.html
printf 'Full model ready for review. Slice correctly blocked. Both reports generated.\n'
