#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
for mode in 0 1; do
  dir=.
  if [[ $mode == 1 ]]; then dir=candidate; fi
  echo "$dir"
  verilator --binary --timing -j 3 -DSYNTHESIS -Wno-PINMISSING -Wno-WIDTH --top-module test --Mdir "$tmp/$mode" test.sv DelayN_6.sv "$dir/PTWFilter.sv" > "$tmp/build"
  "$tmp/$mode/Vtest" "+candidate=$mode"
done
