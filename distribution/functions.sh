#!/usr/bin/env bash
# Fresh output only. Reference statuses are observations, not the oracle.
set -euo pipefail
cd "$(dirname "$0")/.."
source ./env.sh
mkdir -p runs
out=$(mktemp -d "$ROOT/runs/functions.XXXXXXXX")
echo "Reference evidence in $out"
cp corpus/Square*.tla "$out/"
cd "$out"
printf 'model\tproperty\tengine\toption\tstatus\n' >reference.tsv
printf 'encoding\tproperty\tstatus\n' >square-encodings.tsv
run_reference() {
    local log=$1
    shift
    code=0
    timeout 25 "$@" >"$log" 2>&1 || code=$?
}
for f in Square SquareSymbol SquareCapture SquareRecord SquareEqual SquareFinite SquareNat SquareDomain SquareNested SquareWide SquarePower; do
    for p in Inv Bad; do
        printf 'INIT Init\nNEXT Next\nINVARIANT %s\n' "$p" >"$f.cfg"
        for e in apalache tlc stla; do
            case $e in
                apalache) cmd=("$ROOT/tools/apalache/bin/apalache-mc" check --inv="$p" --length=2 "$f.tla") ;;
                tlc) cmd=(java -cp "$ROOT/tools/tla2tools-1.8.0.jar" tlc2.TLC -workers 1 "$f") ;;
                stla) cmd=(stla tlc -workers 1 "$f") ;;
            esac
            run_reference "$f-$p-$e.log" "${cmd[@]}"
            printf '%s\t%s\t%s\tdefault\t%s\n' "$f" "$p" "$e" "$code" >>reference.tsv
        done
    done
done
for enc in oopsla19 arrays funArrays; do
    for p in Inv Bad; do
        run_reference "$enc-$p.log" "$ROOT/tools/apalache/bin/apalache-mc" check --smt-encoding="$enc" --length=2 --inv="$p" Square.tla
        printf '%s\t%s\t%s\n' "$enc" "$p" "$code" >>square-encodings.tsv
    done
done
for f in Square SquareCapture SquareRecord SquareType; do
    for tool in "$ROOT/runs/ridge" "$ROOT/tools/apalache/bin/apalache-mc"; do
        name=$(basename "$tool")
        run_reference "$name-$f.types" "$tool" typecheck --output="$name-$f.json" "$f.tla"
        printf '%s\t%s\t%s\n' "$f" "$name" "$code" >>typecheck.tsv
    done
done
