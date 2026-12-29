#!/usr/bin/env bash
# Enumerate all unary endofunctions on a three-element domain.
set -eu
cd "$(dirname "$0")/.."
source ./env.sh
dir=$(mktemp -d "$ROOT/runs/graphs.XXXXXX")
echo "$dir" >&2
bin=${RIDGE_BIN:-"$ROOT/runs/ridge"}
printf 'property\tengine\tstatus\texpected\n'
failed=0
for prop in Inv Bad;do
    for engine in tlc stla apalache ridge;do
        mkdir "$dir/$prop-$engine"
        cd "$dir/$prop-$engine"
        cp "$ROOT/corpus/FiniteGraphs.tla" .
        printf 'INIT Init\nNEXT Next\nINVARIANT %s\n' "$prop" >FiniteGraphs.cfg
        case "$engine" in
            ridge) cmd=("$bin" check --inv="$prop" --length=1 FiniteGraphs.tla);;
            apalache) cmd=("$ROOT/tools/apalache/bin/apalache-mc" check --inv="$prop" --length=1 FiniteGraphs.tla);;
            tlc) cmd=(java -cp "$ROOT/tools/tla2tools-1.8.0.jar" tlc2.TLC -workers 1 FiniteGraphs);;
            stla) cmd=(stla tlc -workers 1 FiniteGraphs);;
        esac
        want=0
        if [[ $prop == Bad ]];then want=12;fi
        status=0
        timeout 90 "${cmd[@]}" >result.log 2>&1 || status=$?
        if [[ $status != "$want" ]];then failed=1;fi
        printf '%s\t%s\t%s\t%s\n' "$prop" "$engine" "$status" "$want"
    done
done
if ((failed));then exit 1;fi
for engine in apalache ridge;do
    cd "$dir/Bad-$engine"
    trace=$(find . -name violation.itf.json -print -quit)
    test -n "$trace"
    "$bin" tracee FiniteGraphs.tla "$trace" Inv,Bad,Constant --output=replay.json >replay.log
    grep -Fq '"states":[{"Inv":true,"Bad":false,"Constant":true}]' replay.json
done
cmp "$dir/Bad-apalache/replay.json" "$dir/Bad-ridge/replay.json"
