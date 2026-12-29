#!/usr/bin/env bash
# Keep static acceptance separate from evaluating a concrete two-element fold.
set -eu
cd "$(dirname "$0")/.."
source ./env.sh
dir=$(mktemp -d "$ROOT/runs/folds.XXXXXX")
echo "$dir" >&2
bin=${RIDGE_BIN:-"$ROOT/runs/ridge"}
printf 'model\tphase\tengine\tstatus\n'
for name in FoldInt FoldSeed FoldResult;do
    mkdir "$dir/$name"
    cd "$dir/$name"
    cp "$ROOT/corpus/$name.tla" .
    for phase in typecheck check;do
        engines=(ridge apalache)
        args=(typecheck)
        if [[ $phase == check ]];then
            engines+=(tlc stla)
            sed -i '/^====/,$d' "$name.tla"
            cat >>"$name.tla" <<'END'
VARIABLE
  \* @type: Int;
  answer
Init == answer = Value
Next == UNCHANGED answer
Inv == answer = 3
====
END
            printf 'INIT Init\nNEXT Next\nINVARIANT Inv\n' >"$name.cfg"
            args=(check --inv=Inv --length=1)
        fi
        for engine in "${engines[@]}";do
            case "$engine" in
                ridge) cmd=("$bin" "${args[@]}" "$name.tla");;
                apalache) cmd=("$ROOT/tools/apalache/bin/apalache-mc" "${args[@]}" "$name.tla");;
                tlc) cmd=(java -cp "$ROOT/tools/tla2tools-1.8.0.jar" tlc2.TLC -workers 1 "$name");;
                stla) cmd=(stla tlc -workers 1 "$name");;
            esac
            status=0
            timeout 30 "${cmd[@]}" >"$phase-$engine.log" 2>&1 || status=$?
            printf '%s\t%s\t%s\t%s\n' "$name" "$phase" "$engine" "$status"
        done
    done
done
