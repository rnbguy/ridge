#!/usr/bin/env bash
set -euo pipefail
exe=$1
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
model=research/SharedChoice.tla
for n in 1 2; do
  "$exe" simulate --workers="$n" --max-run=5 --length=6 --inv=Coherent --output-traces --out-dir="$tmp/$n" "$model"
  test -s "$tmp/$n/example5.itf.json"
done
diff -r "$tmp/1" "$tmp/2"
for flag in --portfolio --solver-threads=2 --tuning-options=z3.sat.threads=2 --tuning-options=z3.smt.threads=2; do
  dir=$(mktemp -d "$tmp/out.XXXXXXXX")
  "$exe" check "$flag" --length=5 --inv=Coherent --out-dir="$dir" "$model" | grep 'No violation through 5'
  status=0
  "$exe" check "$flag" --length=2 --inv=NoFour --out-dir="$dir" "$model" || status=$?
  test "$status" = 12
  cmp "$dir/violation.itf.json" "$dir/violation1.itf.json"
done
if "$exe" check --portfolio --solver-threads=2 --inv=Coherent "$model"; then exit 1; fi
