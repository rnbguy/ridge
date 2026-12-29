#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source ./env.sh
result=$(mktemp -d "$ROOT/runs/perf.XXXXXXXX")
echo "$result"
unset JVM_ARGS JVM_GC_ARGS
printf 'trial\tcache\telapsed_s\tpeak_kib\n' >"$result/cache.tsv"
for trial in 1 2 3; do
  export XDG_CACHE_HOME="$result/cache-$trial"
  for mode in empty populated; do
    /usr/bin/time -q -f "$trial\t$mode\t%e\t%M" -a -o "$result/cache.tsv" \
      "$ROOT/runs/ridge" check --inv=Inv --length=1 --out-dir="$result/$trial-$mode" "$ROOT/examples/NatCounter.tla" >"$result/$trial-$mode.log"
    grep -q 'No violation through 1' "$result/$trial-$mode.log"
  done
  rm -rf -- "$XDG_CACHE_HOME"
done
unset XDG_CACHE_HOME
"$ROOT/runs/parity" bench "$ROOT" "$ROOT/runs/ridge" "$result/trials" >"$result/timing.tsv"
echo PASS
