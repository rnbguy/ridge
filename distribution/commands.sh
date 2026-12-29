#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source ./env.sh
exe="${RIDGE_BIN:-$ROOT/runs/ridge}"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cp examples/NatCounter.tla "$tmp"
cd "$tmp"
printf '%s\n' '{"checker":{"init":"Init","next":"Next","length":1,"inv":["Inv"],"smt-encoding":"arrays"}}' >conf.json
"$exe" config --enable-stats=false
"$exe" check --config-file=conf.json NatCounter.tla |grep 'No violation through 1'
status=0
"$exe" check --config-file=conf.json --length=4 NatCounter.tla || status=$?
test "$status" = 12
"$exe" tracee NatCounter.tla _ridge-out/violation.itf.json x,Inv --output=evaluated.json
grep -Fq '{"x":{"#bigint":"-1"},"Inv":false}' evaluated.json
"$exe" transpile --inv=Inv NatCounter.tla --output=counter.vmt
for attr in next init trans invar-property;do grep -q ":$attr " counter.vmt;done
for solver in z3 cvc5;do
 args=(cvc5 --lang=smt2 --incremental)
 if [[ $solver == z3 ]];then args=("$ROOT/tools/z3py/bin/z3" -in); fi
 { echo '(set-logic ALL)'; cat counter.vmt; echo '(assert ridge_init) (assert ridge_trans) (assert ridge_inv_0) (check-sat) (assert (distinct v_x_1 2)) (check-sat)'; } | "${args[@]}" >"$solver.out" 2>"$solver.err"
 test "$(cat "$solver.out")" = $'sat\nunsat'
 echo "$solver: sat for initial transition, unsat for x_next != 2"
done
cp "$ROOT"/corpus/{Square,SquareLoop,SquareNat,SquareWide}.tla .
status=0
"$exe" check --inv=Bad --length=2 --out-dir=square Square.tla || status=$?
test "$status" = 12
"$exe" tracee Square.tla square/violation.itf.json Inv,Bad --output=values.json
grep -Fq '{"Inv":true,"Bad":false}' values.json
status=0
"$exe" check --length=1 --temporal=Event --out-dir=lasso SquareLoop.tla || status=$?
test "$status" = 12
grep -Fq '"index":1' lasso/violation.itf.json
sed 's/f\[3\] = 9/f[-3] = 9/' SquareNat.tla >changed
mv changed SquareNat.tla
status=0
"$exe" check --inv=Inv --length=1 SquareNat.tla >invalid.log 2>&1 || status=$?
test "$status" = 1
grep -Fq 'undefined property application' invalid.log
"$exe" check --inv=Inv --length=2 SquareWide.tla |grep 'No violation through 2'
cp "$ROOT"/corpus/{SquareRecord,SquareType}.tla .
"$exe" typecheck --output=record.json SquareRecord.tla
grep -Fq '"type":"(() => (Int -> { pos: Bool, sq: Int }))","name":"F"' record.json
status=0
"$exe" typecheck SquareType.tla >types.log 2>&1 || status=$?
test "$status" = 120
grep -Fq 'SquareType.tla:6:9-6:33' types.log
cp "$ROOT"/corpus/Fold{Int,Seed,Result}.tla .
"$exe" typecheck FoldInt.tla
for model in FoldSeed FoldResult;do
    status=0
    "$exe" typecheck "$model.tla" >"$model.log" 2>&1 || status=$?
    test "$status" = 120
    grep -q 'Type mismatch' "$model.log"
done
cp "$ROOT"/corpus/{CurriedState,ComposeOps,TypeUnused,DeadRecord,EnabledRecord}.tla .
"$exe" typecheck --output=op.json ComposeOps.tla
grep -Fq '"type":"((((a0) => a0), a0) => a0)","name":"Twice"' op.json
status=0
"$exe" typecheck TypeUnused.tla >unused.log 2>&1 || status=$?
test "$status" = 120
grep -Fq 'TypeUnused.tla:4:14-4:22' unused.log
status=0
"$exe" check --inv=Bad --length=2 --out-dir=curried CurriedState.tla || status=$?
test "$status" = 12
"$exe" tracee CurriedState.tla curried/violation.itf.json Inv,Bad --output=curried.json
grep -Fq '{"Inv":true,"Bad":false}' curried.json
"$exe" check --exact-deadlock --inv=Inv --length=4 EnabledRecord.tla |grep 'No violation through 4'
status=0
"$exe" check --exact-deadlock --inv=Inv --length=4 --out-dir=dead DeadRecord.tla || status=$?
test "$status" = 12
grep -Fq '"description":"Deadlock"' dead/violation.itf.json
grep -Fq '"index":2' dead/violation.itf.json
cp "$ROOT"/corpus/{RecCycle,RecOutside,ChooseStable,RecArgs,RecCapture}.tla .
for model in RecCycle RecOutside;do
    status=0
    "$exe" check --inv=Inv "$model.tla" >"$model.log" 2>&1 || status=$?
    test "$status" = 1
done
grep -Fq 'Cyclic recursive function dependency' RecCycle.log
grep -Fq 'Recursive application outside domain' RecOutside.log
"$exe" check --inv=Inv ChooseStable.tla |grep 'No violation through 10'
for model in RecArgs RecCapture ChooseStable;do
    status=0
    "$exe" check --inv=Bad --out-dir="$model" "$model.tla" || status=$?
    test "$status" = 12
    trace="$model/violation.itf.json"
    if [[ $model == ChooseStable ]];then
        grep -Fq '"index":0},"x":{"#bigint":"2"}' "$trace"
        status=0
        "$exe" tracee ChooseStable.tla "$trace" Inv --output=ambiguous.json >ambiguous.log 2>&1 || status=$?
        test "$status" = 1
        grep -Fq "Non-unique trace value" ambiguous.log
    else
        grep -Fq '"index":2' "$trace"
        "$exe" tracee "$model.tla" "$trace" Inv,Bad --output="$model.json"
        grep -Fq '{"Inv":true,"Bad":false}' "$model.json"
    fi
done
cp "$ROOT/runs/audit/tla/Rec6.tla" .
status=0
"$exe" check --inv=Inv --length=10 --out-dir=rec6 Rec6.tla || status=$?
test "$status" = 12
trace=rec6/violation.itf.json
grep -Fq '"description":"Deadlock"' "$trace"
grep -Fq '"index":5' "$trace"
grep -Fq '"count":{"#bigint":"15"}' "$trace"
"$exe" tracee Rec6.tla "$trace" Inv --output=rec6.json
test "$(grep -o '"Inv":true' rec6.json | wc -l)" = 6
echo PASS
