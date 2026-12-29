#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
source ./env.sh
dir=$(mktemp -d "$ROOT/runs/projection.XXXXXX")
echo "$dir" >&2
bin=${RIDGE_BIN:-"$ROOT/runs/ridge"}
printf 'view\tengine\tstatus\texpected\n'
for view in Visible Hidden;do
    for engine in ridge cfg tlc stla;do
        mkdir "$dir/$view-$engine"
        cd "$dir/$view-$engine"
        cp "$ROOT/corpus/FairHidden.tla" .
        printf 'SPECIFICATION %sSpec\nPROPERTY Progress\n' "$view" >FairHidden.cfg
        case "$engine" in
            ridge) cmd=("$bin" check --length=4 --temporal="$view" FairHidden.tla);;
            cfg) cmd=("$bin" check --length=4 --config=FairHidden.cfg FairHidden.tla);;
            tlc) cmd=(java -cp "$ROOT/tools/tla2tools-1.8.0.jar" tlc2.TLC -workers 1 FairHidden);;
            stla) cmd=(stla tlc -workers 1 FairHidden);;
        esac
        want=0
        if [[ $view == Hidden ]];then
            want=12
            if [[ $engine == tlc || $engine == stla ]];then want=13;fi
        fi
        status=0
        timeout 25 "${cmd[@]}" >result.log 2>&1 || status=$?
        printf '%s\t%s\t%s\t%s\n' "$view" "$engine" "$status" "$want"
        test "$status" = "$want"
    done
done
