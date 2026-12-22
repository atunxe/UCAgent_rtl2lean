#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
for mode in 0 1; do
  dir=.
  if [[ $mode == 1 ]]; then dir=candidate; fi
  echo "$dir"
  iverilog -g2012 -DSYNTHESIS -s test -o "$tmp/sim" test.sv DelayN_6.sv "$dir/PTWRepeaterNB.sv"
  vvp "$tmp/sim" "+candidate=$mode"
done
