#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p release
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
if [[ $(uname -s) == Darwin ]]; then asset=ridge-macos-arm64; else asset=ridge-linux-arm64; fi
cp runs/ridge "release/$asset"
exe="$PWD/release/$asset"
distribution/parallel.sh "$exe"
cp corpus/PackageOption.tla corpus/RelationLength.tla examples/NatCounter.tla "$work/"
cd "$work"
env -i HOME="$work" PATH=/usr/bin:/bin "$exe" check --inv=Inv --length=1 PackageOption.tla
for solver in z3 cvc5; do
  status=0
  env -i HOME="$work" PATH=/usr/bin:/bin "$exe" check --smt-solver="$solver" --length=4 --inv=Inv --out-dir="$solver" NatCounter.tla || status=$?
  test "$status" = 12 && test -s "$solver/violation.itf.json" || exit 1
done
env -i HOME="$work" PATH=/usr/bin:/bin "$exe" check --relational --no-deadlock --length=2 --inv=Inv RelationLength.tla |grep -F 'No violation through 2'
if [[ $(uname -s) == Darwin ]]; then
  for component in ridge-core ridge-rpc; do
    codesign --verify --strict "$work"/.cache/ridge/*/bin/"$component"
  done
fi
