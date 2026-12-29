#!/usr/bin/env bash
# Keep the specification and traces from each engine in separate directories.
set -euo pipefail
cd "$(dirname "$0")/.."
source ./env.sh
bin=${RIDGE_BIN:-"$ROOT/runs/ridge"}
work=$(mktemp -d "$ROOT/runs/guarded.XXXXXXXX")
echo "$work" >&2
for name in ${MODELS:-Mutual MutualTree MutualSet RecGuard RecAlias MapFold MapGuard TestFolds RecNat RecInt RecPrefix ArrayRows EnabledBounds EnabledView};do
    source="$ROOT/corpus/$name.tla"
    props=(Inv Bad)
    if [[ $name == TestFolds ]];then
        source="$ROOT/runs/audit/tla/TestFolds.tla"
        props=(AllTests)
    fi
    for prop in "${props[@]}";do
        for engine in ${ENGINES:-ridge apalache tlc stla};do
            dir="$work/$name-$prop-$engine"
            mkdir "$dir"
            cd "$dir"
            cp "$source" .
            printf 'INIT Init\nNEXT Next\nINVARIANT %s\n' "$prop" >"$name.cfg"
            if [[ $engine == tlc || $engine == stla ]];then
                # Explicit exploration needs finite initial states and a variable.
                sed -i 's/ n \\in Int :/ n \\in (-2)..6 :/' "$name.tla"
                if [[ $name == RecPrefix ]]; then sed -i 's/(-2)\.\.6/(-2)..19/' "$name.tla"; fi
                if [[ $name == TestFolds ]];then
                    sed -i 's/^Init == TRUE/VARIABLE running\nInit == running = TRUE/;s/^Next == TRUE/Next == UNCHANGED running/' "$name.tla"
                fi
                cp "$ROOT/corpus/community/Folds.tla" .
            fi
            case $engine in
                ridge) cmd=("$bin" check --inv="$prop" --length=5 "$name.tla");;
                apalache) cmd=("$ROOT/tools/apalache/bin/apalache-mc" check --inv="$prop" --length=5 "$name.tla");;
                tlc) cmd=(java -cp "$ROOT/tools/tla2tools-1.8.0.jar" tlc2.TLC -workers 1 "$name");;
                stla) cmd=(stla tlc -workers 1 "$name");;
                *) exit 2;;
            esac
            status=0
            timeout 40 "${cmd[@]}" >result.log 2>&1 || status=$?
            depth=-
            if [[ $status == 12 ]];then
                if [[ $engine == ridge ]];then
                    depth=$(awk '/^Violation at / {print int($3)}' result.log)
                elif [[ $engine == apalache ]];then
                    depth=$(awk '/^State [0-9]+: .*violated/ {print int($2);exit}' result.log)
                    test -n "$depth"
                else
                    depth=$(awk '/violated by the initial state/ {n=1} /^State [0-9]+:/ {n++} END{if (!n) exit 1;print n-1}' result.log)
                fi
            fi
            printf '%s\t%s\t%s\t%s\t%s\n' "$name" "$prop" "$engine" "$status" "$depth"
        done
    done
done
