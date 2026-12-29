#!/usr/bin/env bash
# Collect independently exported ADR-005 files. Keep failures in the manifest.
set -eu
cd "$(dirname "$0")/.."
source ./env.sh
out=${1:?provide a fresh absolute output directory}
bin=${2:-"$ROOT/runs/ridge"}
[[ $out == /* ]]
mkdir "$out"
{ awk -F'\t' '$2=="0" {print "runs/audit/" $1}' evidence/snowcat.tsv
  printf '%s\n' corpus/{ComposeOps,Curried,GraphValues,CurriedState}.tla
} >"$out/files"
cd "$out"
while read -r path; do
    model=$(basename "$path" .tla)
    for tool in apalache ridge;do
        exe=$bin
        if [[ $tool == apalache ]];then exe="$ROOT/tools/apalache/bin/apalache-mc";fi
        status=0
        timeout 25 "$exe" typecheck --output="$tool-$model.json" "$ROOT/$path" >"$tool-$model.log" 2>&1 || status=$?
        printf '%s\t%s\t%s\n' "$model" "$tool" "$status" >>exports.tsv
    done
done <files
