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

# Compare like-for-like liveness. The explicit checkers require a generator
# for Advance. The finite interval is exact on reachable nonnegative states.
for prop in Reach Miss Progress Stuck; do
    case $prop in
        Reach|Miss) model=ScalarLoop;;
        *) model=EnabledBounds;;
    esac
    for engine in ridge tlc stla; do
        mkdir "$dir/$prop-$engine"
        cd "$dir/$prop-$engine"
        cp "$ROOT/corpus/$model.tla" .
        opts=("--temporal=$prop")
        if [[ $model == ScalarLoop ]]; then
            printf 'SPECIFICATION Spec\nPROPERTY %s\n' "$prop" >"$model.cfg"
            opts=("--config=$model.cfg")
        else
            printf 'INIT Init\nNEXT Next\nPROPERTY %s\n' "$prop" >"$model.cfg"
            if [[ $engine != ridge ]]; then
                sed -i "s/^Advance == .*/Advance == x' \\\\in 0..2 \\/\\\\ x' > x/" "$model.tla"
            fi
        fi
        case $engine in
            ridge) cmd=("$bin" check --length=4 "${opts[@]}" "$model.tla");;
            tlc) cmd=(java -cp "$ROOT/tools/tla2tools-1.8.0.jar" tlc2.TLC -workers 1 "$model");;
            stla) cmd=(stla tlc -workers 1 "$model");;
        esac
        want=0
        if [[ $prop == Miss || $prop == Stuck ]];then
            want=13
            if [[ $engine == ridge ]];then want=12;fi
        fi
        status=0
        timeout 40 "${cmd[@]}" >result.log 2>&1 || status=$?
        printf '%s\t%s\t%s\t%s\n' "$prop" "$engine" "$status" "$want"
        test "$status" = "$want"
        if [[ $prop == Miss ]];then
            if [[ $engine == ridge ]];then
                grep -Fq '"loopStart":1,' _ridge-out/violation.itf.json
            else
                grep -Fq 'Back to state 2:' result.log
            fi
        fi
    done
done
