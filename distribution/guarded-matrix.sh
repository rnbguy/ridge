#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source ./env.sh
exe=${RIDGE_BIN:-"$ROOT/runs/ridge"}
work=$(mktemp -d "$ROOT/runs/guarded-matrix.XXXXXXXX")
echo "$work" >&2
cd "$work"
for model in Mutual MutualTree MutualSet RecGuard RecAlias MapFold MapGuard RecNat RecInt RecPrefix ArrayRows; do
    file="$ROOT/corpus/$model.tla"
    case $model in
        Mutual) depth=1;;
        MutualTree|RecNat|RecInt) depth=3;;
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
for model in RecNat ArrayRows; do
    for mode in oopsla19 arrays funArrays; do
        status=0
        timeout 40 "$exe" check --smt-encoding="$mode" --inv=Unsafe "$ROOT/corpus/$model.tla" >"$model-$mode/unsafe.log" 2>&1 || status=$?
        test "$status" = 1
        grep -Fq 'Potential undefined property application' "$model-$mode/unsafe.log"
    done
done

# Check the actual loop, since a repeated state alone need not witness failure.
for solver in z3 cvc5; do
    base=("$exe" check --length=4 --smt-solver="$solver")
    file="$ROOT/corpus/ScalarLoop.tla"
    timeout 40 "${base[@]}" --temporal=Reach "$file" >"$solver-reach.log"
    status=0
    timeout 40 "${base[@]}" --temporal=Miss --out-dir="$solver" "$file" >"$solver-miss.log" || status=$?
    test "$status" = 12
    trace="$solver/violation.itf.json"
    grep -Fq '"loopStart":1,' "$trace"
    test "$(grep -o '"#bigint":"[0-9]*"' "$trace" | cut -d'"' -f4 | paste -sd,)" = 0,1,2,1
done

for model in EnabledBounds EnabledView;do
    file="$ROOT/corpus/$model.tla"
    timeout 40 "$exe" check --length=4 --inv=Inv "$file" >"$model-pass.log"
    status=0
    timeout 40 "$exe" check --length=4 --inv=Bad --out-dir="$model" "$file" >"$model-bad.log" || status=$?
    test "$status" = 12
    grep -Fq "Violation at 1." "$model-bad.log"
done
file="$ROOT/corpus/EnabledBounds.tla"
timeout 40 "$exe" check --length=4 --temporal=Progress "$file" >progress.log
status=0
timeout 40 "$exe" check --length=4 --temporal=Stuck --out-dir=stuck "$file" >stuck.log || status=$?
test "$status" = 12
grep -Fq '"loopStart":1,' stuck/violation.itf.json

file="$ROOT/corpus/ProjectedErrors.tla"
printf '%s\n' '{"out-dir":"many","checker":{"inv":["Inv"],"view":"View","max-error":2,"length":2,"tuning":{"smt.randomSeed":"7"}}}' >options.json
status=0
timeout 40 "$exe" check --config-file=options.json "$file" >multi.log || status=$?
test "$status" = 12
grep -Fq 'Found 2 error(s)' multi.log
test "$(grep -ho '"#bigint":"[0-9]*"' many/violation[12].itf.json | cut -d'"' -f4 | sort | paste -sd,)" = 2,3
status=0
timeout 40 "$exe" check --config-file=options.json --out-dir=one --max-error=1 "$file" >one.log || status=$?
test "$status" = 12
test -s one/violation1.itf.json && test ! -e one/violation2.itf.json

# A projected lasso keeps its back edge. ENABLED needs the inferred state types.
timeout 40 "$exe" tracee "$ROOT/corpus/ScalarLoop.tla" z3/violation.itf.json x --output=loop.json >loop.log
grep -Fq '"loopStart":1' loop.json
timeout 40 "$exe" tracee "$ROOT/corpus/EnabledBounds.tla" EnabledBounds/violation.itf.json Inv,Bad --output=bounds.json >bounds.log
grep -Fq '{"Inv":true,"Bad":true},{"Inv":true,"Bad":false}' bounds.json

# Check both outcomes. An empty initial relation also exits with 12.
for spec in 'Allocation Valid Same 1' 'OverrideWindow Correct Stale 1' 'OverrideInt Correct Stale 0' 'Journal Consistent Empty 1' 'RecSymbol Inv Bad 0' 'ProductIndex Inv Bad 0' 'FiniteRecInput Inv Bad 0' 'BoundedBox Inv Bad 1' 'RelationBox Inv Bad 1'; do
    read -r model good bad depth <<<"$spec"
    for mode in oopsla19 arrays funArrays; do
        dir="$model-$mode"
        mkdir "$dir"
        base=("$exe" check --smt-encoding="$mode" --length=2 --out-dir="$dir")
        timeout 40 "${base[@]}" --inv="$good" "$ROOT/corpus/$model.tla" >"$dir/pass.log" 2>&1
        grep -Fq 'No violation through 2' "$dir/pass.log"
        status=0
        timeout 40 "${base[@]}" --inv="$bad" "$ROOT/corpus/$model.tla" >"$dir/bad.log" 2>&1 || status=$?
        test "$status" = 12
        grep -Fq "Violation at $depth." "$dir/bad.log"
        test -s "$dir/violation.itf.json"
    done
done
