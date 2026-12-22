#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
for flag in original candidate; do
  define='' limit='-set vs 1 -set g 2' expect='FAIL!'
  if [[ "$flag" == candidate ]]; then define=-DFIRST_VS; limit=''; expect='SUCCESS!'; fi
  echo "$flag"
  yosys -p "read_verilog -sv TlbAccessCheck.sv; read_verilog -sv $define test.sv; prep -top test -flatten; sat -prove ok 1 -show-inputs -show-outputs $limit" > "$tmp/sat"
  grep 'SAT proof finished' "$tmp/sat" | grep -F "$expect"
done
