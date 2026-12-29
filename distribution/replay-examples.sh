#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source ./env.sh
tag=${1:?pass an examples run name}
for producer in ridge apalache; do
  dir="$ROOT/runs/step/$tag-DieHard-$producer"
  cd "$dir"
  trace=$(find . -name violation.itf.json |head -1)
  test -n "$trace"
  ridge replay --inv=NotSolved --trace="$trace" DieHard.tla >Replay.tla
  printf 'INIT ReplayInit\nNEXT ReplayNext\nINVARIANT Witness\n' >Replay.cfg
  for consumer in tlc stla; do
    cmd=(stla tlc)
    if [[ $consumer == tlc ]]; then cmd=(java -cp "$ROOT/tools/tla2tools-1.8.0.jar" tlc2.TLC);fi
    code=0
    timeout 25 "${cmd[@]}" -deadlock -workers 1 Replay >"$consumer-replay.log" 2>&1 || code=$?
    test "$code" = 12
    grep -q 'Invariant Witness is violated' "$consumer-replay.log"
    grep -q 'depth of the complete state graph search is 7' "$consumer-replay.log"
    printf '%s\t%s\t6\tvalidated\n' "$producer" "$consumer"
  done
done
