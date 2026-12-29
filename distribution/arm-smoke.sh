#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p release
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
if [[ $(uname -s) == Darwin ]]; then
  cp runs/ridge-macos-arm64.tar.gz release/
  tar -xzf runs/ridge-macos-arm64.tar.gz -C "$work"
  exe="$work/ridge-macos-arm64/ridge"
else
  cp runs/ridge release/ridge-linux-arm64
  exe="$PWD/release/ridge-linux-arm64"
fi
distribution/parallel.sh "$exe"
cp examples/NatCounter.tla "$work/"
cd "$work"
for solver in z3 cvc5; do
  status=0
  env -i HOME="$work" PATH=/usr/bin:/bin "$exe" check --smt-solver="$solver" --length=4 --inv=Inv --out-dir="$solver" NatCounter.tla || status=$?
  test "$status" = 12 && test -s "$solver/violation.itf.json" || exit 1
done
