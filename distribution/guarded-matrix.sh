#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source ./env.sh
exe=${RIDGE_BIN:-"$ROOT/runs/ridge"}
work=$(mktemp -d "$ROOT/runs/guarded-matrix.XXXXXXXX")
echo "$work" >&2
cd "$work"
for model in Mutual MutualTree MutualSet RecGuard RecAlias MapFold MapGuard; do
    file="$ROOT/corpus/$model.tla"
    case $model in
        Mutual) depth=1;;
        MutualTree) depth=3;;
        MapFold) depth=2;;
        *) depth=0;;
    esac
    for mode in oopsla19 arrays funArrays; do
        dir="$model-$mode"
        mkdir "$dir"
        base=("$exe" check --smt-encoding="$mode" --length=5)
        timeout 40 "${base[@]}" --inv=Inv "$file" >"$dir/pass.log" 2>&1
        grep -Fq 'No violation through 5' "$dir/pass.log"
        status=0
        timeout 40 "${base[@]}" --inv=Bad --out-dir="$dir" "$file" >"$dir/bad.log" 2>&1 || status=$?
        test "$status" = 12
        grep -Fq "Violation at $depth." "$dir/bad.log"
        timeout 40 "$exe" tracee "$file" "$dir/violation.itf.json" Inv,Bad --output="$dir/replay.json" >"$dir/replay.log" 2>&1
        test "$(grep -o '"Inv":true' "$dir/replay.json" | wc -l)" = "$((depth+1))"
        grep -Fq '{"Inv":true,"Bad":false}]}' "$dir/replay.json"
        printf '%s\t%s\t5\t%s\tvalidated\n' "$model" "$mode" "$depth"
    done
done
status=0
timeout 40 "$exe" check --inv=Inv "$ROOT/corpus/RecHole.tla" >hole.log 2>&1 || status=$?
test "$status" = 1
grep -Fq 'Potential undefined property application' hole.log
for model in MapWrong MapOutside;do
    status=0
    timeout 40 "$exe" check --inv=Inv "$ROOT/corpus/$model.tla" >"$model.log" 2>&1 || status=$?
    if [[ $model == MapWrong ]];then
        test "$status" = 120
        grep -Fq 'Type mismatch' MapWrong.log
    else
        test "$status" = 1
        grep -Fq 'Cyclic recursive function dependency' MapOutside.log
    fi
done
