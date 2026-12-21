#!/usr/bin/env bash
# Requires the original verification folders and the isolated fixes. Uses fresh output paths.
set -euo pipefail
src=$(cd -- "$(dirname -- "$0")" && pwd -P)
wf=$(realpath -- "${1:-$HOME/.local/bin/rtl2lean-workflow}")
projects="$HOME/projects/rtl2lean-verify"
mkdir -p "$HOME/rtl2lean-runs"
root=$(mktemp -d "$HOME/rtl2lean-runs/mmu-regression.XXXXXXXX")
echo "$root"
check() {
    local tag=$1 want=$2 model=$3 lock=$4 inventory=${5:-config_evidence.json} rc=0
    "$wf" verify-locked --model "$model" --lock "$lock" --plan plan_functions.md \
        --inventory "$inventory" --out "$root/$tag" || rc=$?
    if (( rc != want )); then echo "$tag: expected $want, got $rc" >&2; exit 1; fi
}
cd "$projects/tlbfa"
check tlbfa-cex 1 build/locked build/lock2.json
cd fix-reset-flush
check tlbfa-fixed 0 build/locked build/results/input_lock.json
cd "$projects/ptwfilter"
check ptwfilter-cex 1 build/formal/model config_model.lock.json
cd fix-reset-flush
check open10 3 build/formal/model config_model.lock.json
check complete 0 build/formal/model config_model.lock.json config_evidence_all.json
"$wf" native replay build/formal/model "$root/complete/result_proof.json" \
    --out "$root/replay" --test-cycles 12 --test-traces 1024
"$wf" register-bridge --model build/formal/model --signal mon_outstanding \
    --signal inflight_counter --signal mon_started --signal io_tlb_resp_bits_data_s2xlate --out "$root/bridge"
python3 "$src/check_mmu_results.py" "$root"
