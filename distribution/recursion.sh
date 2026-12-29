#!/usr/bin/env bash
# Run the original models with the same invariant, plus finite explicit controls.
set -eu
cd "$(dirname "$0")/.."
source ./env.sh
dir=$(mktemp -d "$ROOT/runs/recursion.XXXXXXXX")
echo "$dir" >&2
bin=${RIDGE_BIN:-"$ROOT/runs/ridge"}
printf 'model\tproperty\tdepth\tengine\tstatus\n'
for i in 1 2 3 4 5 6 8 9 10 11 12 Capture Args;do
    name=Rec$i
    source="$ROOT/runs/audit/tla/$name.tla"
    length=10
    props=(Inv)
    limit=
    case "$i" in
        1|5) length=5;;
        2) length=5;limit='size <= 5';;
        3) limit='n <= 10';;
        8) limit='n <= 11';;
        9) length=3;;
        Capture|Args) source="$ROOT/corpus/$name.tla";length=4;props+=(Bad);;
    esac
    for prop in "${props[@]}";do
        for engine in ${ENGINES:-ridge apalache tlc stla};do
            mkdir "$dir/$name-$prop-$engine"
            cd "$dir/$name-$prop-$engine"
            cp "$source" .
            printf 'INIT Init\nNEXT Next\nINVARIANT %s\n' "$prop" >"$name.cfg"
            if [[ -n $limit && ( $engine == tlc || $engine == stla ) ]]; then
                sed -i "/^=====* *$/i WithinBound == $limit" "$name.tla"
                echo 'CONSTRAINT WithinBound' >>"$name.cfg"
            fi
            case "$engine" in
                ridge) cmd=("$bin" check --inv="$prop" --length="$length" "$name.tla");;
                apalache) cmd=("$ROOT/tools/apalache/bin/apalache-mc" check --inv="$prop" --length="$length" "$name.tla");;
                tlc) cmd=(java -cp "$ROOT/tools/tla2tools-1.8.0.jar" tlc2.TLC -workers 1 "$name");;
                stla) cmd=(stla tlc -workers 1 "$name");;
            esac
            status=0
            timeout 40 "${cmd[@]}" >result.log 2>&1 || status=$?
            printf '%s\t%s\t%s\t%s\t%s\n' "$name" "$prop" "$length" "$engine" "$status"
        done
    done
done
