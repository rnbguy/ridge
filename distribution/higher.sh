#!/bin/bash
set -u
cd "$(dirname "$0")/.."
source ./env.sh
dir=$(mktemp -d "$ROOT/runs/comparison.XXXXXX")
echo "$dir" >&2
cp corpus/{Curried,CurriedState,FairPrefix,GraphValues,SymbolicFamily,FunctionSet,GuardedRead,ComposeOps,FairProjection,FairDependent,FairExists,EnabledRecord,DeadRecord}.tla "$dir"
cd "$dir"
printf 'model\tproperty\tengine\tstatus\n'
for spec in *.tla;do
 f=${spec%.tla}
 props=(Inv Bad)
 if [[ $f == Fair* ]];then props=(Weak Strong);elif [[ $f == DeadRecord ]];then props=(Inv);fi
 for p in "${props[@]}";do
  args=(--length=4 --inv="$p")
  printf 'INIT Init\nNEXT Next\nINVARIANT %s\n' "$p" >"$f.cfg"
  if [[ $f == Fair* ]];then
    args=(--length=4 --temporal="$p")
    printf 'SPECIFICATION %sSpec\nPROPERTY Progress\n' "$p" >"$f.cfg"
  fi
  for engine in apalache tlc stla; do
   case "$engine" in
    apalache) cmd=("$ROOT/tools/apalache/bin/apalache-mc" check "${args[@]}" "$spec");;
    tlc) cmd=(java -cp "$ROOT/tools/tla2tools-1.8.0.jar" tlc2.TLC -workers 1 "$f");;
    stla) cmd=(stla tlc -workers 1 "$f");;
   esac
   timeout 25 "${cmd[@]}" >"$f-$p-$engine.log" 2>&1
   printf '%s\t%s\t%s\t%s\n' "$f" "$p" "$engine" "$?"
  done
 done
done
