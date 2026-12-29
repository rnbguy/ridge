#!/bin/bash
set -u
cd "$(dirname "$0")/.."
source ./env.sh
tag=${1:?select a fresh run name}
bin=${2:-"$ROOT/runs/ridge"}
mkdir -p runs/step
rev=edebd2a47f09eb49e8c5a2fe6ea02259bed252f2
if ! test -d runs/step/upstream; then
 git clone --filter=blob:none --no-checkout https://github.com/tlaplus/Examples.git runs/step/upstream || exit 1
 git -C runs/step/upstream checkout "$rev" -- specifications/DieHard specifications/SpecifyingSystems/HourClock || exit 1
fi
printf 'model\tengine\tstatus\tseconds\n'

for entry in 'DieHard DieHard Init Next NotSolved' 'SpecifyingSystems/HourClock APHourClock HCini HCnxt HCini' 'DieHard APDieHarder Init Next TypeOK'; do
 read -r dir name init next inv <<<"$entry"
 for engine in ridge apalache tlc stla; do
  work="$ROOT/runs/step/$tag-$name-$engine"; mkdir "$work" || exit 1;cd "$work" || exit 1
  git -C "$ROOT/runs/step/upstream" archive "$rev:specifications/$dir" |tar -xf - || exit 1
  if [[ $name == DieHard ]]; then
    sed -i '/^VARIABLES big,/,+1cVARIABLES\n    \\* @type: Int;\n    big,\n    \\* @type: Int;\n    small' DieHard.tla
    sed -i '/^Spec ==/i\\\* @type: () => <<Int, Int>>;\nvars == <<big, small>>' DieHard.tla
    sed -i '/^Spec ==/s/_<<big, small>>/_vars/' DieHard.tla
  fi
  args=(check --init="$init" --next="$next" --inv="$inv" --length=10 "$name.tla")
  if [[ $name == APDieHarder ]];then args=(check --config="$name.cfg" --length=5 "$name.tla");fi
  case $engine in
    ridge) cmd=("$bin" "${args[@]}");;
    apalache) cmd=("$ROOT/tools/apalache/bin/apalache-mc" "${args[@]}");;
    tlc) cmd=(java -cp "$ROOT/tools/tla2tools-1.8.0.jar" tlc2.TLC -workers 1 "$name");;
    stla) cmd=(stla tlc -workers 1 "$name");;
  esac
  /usr/bin/time -q -f %e -o seconds timeout 35 "${cmd[@]}" >log 2>&1
  printf '%s\t%s\t%s\t%s\n' "$name" "$engine" "$?" "$(cat seconds)"
 done
done
