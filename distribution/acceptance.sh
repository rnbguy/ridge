#!/usr/bin/env bash
# Orchestrate the Blood oracles on a provisioned Linux host.
set -euo pipefail
cd "$(dirname "$0")/.."
source env.sh
p=$1
bin=$2
r=$3
export JVM_ARGS="-Xmx1600m -XX:ActiveProcessorCount=2" JVM_GC_ARGS="-XX:+UseSerialGC"
# Keep the raw application inputs separate from replay's TLC module path.
bare="$ROOT/tools/reference/test/tla"
"$p" apalache-ir "$ROOT" "$bin" "$r-apa-ir" >"$r-apa-ir.tsv"
"$p" roundtrip "$ROOT" "$bin" "$r-roundtrip" >"$r-roundtrip.tsv"
"$p" structured-replay "$ROOT" "$bin" "$r-structured" >"$r-structured.tsv"
"$p" consumers "$ROOT" "$bin" "$r-consumers" >"$r-consumers.tsv"
"$p" findings "$ROOT/research/audit-9ef270f" "$bin" "$r-audit" >"$r-audit.tsv"
"$p" findings "$ROOT/research/soundness" "$bin" "$r-soundness" >"$r-soundness.tsv"
"$p" metamorphic "$ROOT" "$bin" "$r-meta" >"$r-meta.tsv"
"$p" schedule "$ROOT" "$bin" "$r-schedule" >"$r-schedule.tsv"
"$p" finite "$ROOT" "$bin" "$r-finite" >"$r-finite.tsv"
# Raw mismatches are resolved by the versioned policy in 'gate' below.
"$p" cli evidence/cli.tsv "$bin" "$bare" "$r-cli" 90 >"$r-cli.tsv" || test $? = 1
"$p" snowcat evidence/snowcat.tsv "$bin" "$bare" "$r-types" 15 >"$r-types.tsv"
"$p" docs evidence/current/docs.tsv "$bin" "$ROOT/runs/audit" "$r-docs" 18 >"$r-docs.tsv"
(cd "$ROOT/runs/audit/tla/bin-search" && sha256sum -c "$ROOT/evidence/tutorial-v1.sha256")
"$p" tutorial evidence/current/tutorial.tsv "$bin" "$ROOT/runs/audit/tla/bin-search" "$r-tut" 90 >"$r-tut.tsv" || test $? = 1
for mode in regress explicit e2e; do
  "$p" "$mode" "$ROOT" "$bin" "$r-$mode" >"$r-$mode.tsv"
done
"$p" gate "$ROOT" "$r"
"$p" audit "$ROOT" "$bin" "$ROOT/runs/audit/tla" "$r-cli" "$r-numbered" >"$r-numbered.tsv"
diff -u <(LC_ALL=C sort evidence/semantics/numbered.tsv) <(LC_ALL=C sort "$r-numbered.tsv")
# Pin independent decisions and first-bad depths separately from CLI parity.
(
  cd research/independence
  (cd code && blood build --release -o "$r-models")
  "$r-models" gate "$ROOT" "$bin" "$r-independent" >"$r-independent.tsv"
  "$r-models" grid "$ROOT" "$bin" "$r-independent-grid" >"$r-independent-grid.tsv"
  "$r-models" explicit "$ROOT" "$bin" "$r-independent-explicit" >"$r-independent-explicit.tsv"
  "$r-models" replay "$ROOT" "$bin" "$r-independent" >"$r-independent-replay.tsv"
  "$r-models" controls "$ROOT" "$bin" "$r-controls" >"$r-controls.tsv"
)
