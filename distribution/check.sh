#!/usr/bin/env bash
# Run from a provisioned source checkout with the dependencies in SETUP.md.
set -euo pipefail
cd "$(dirname "$0")/.."
source ./env.sh
mkdir -p runs
out=$(mktemp -d "$ROOT/runs/check.XXXXXXXX")
echo "Results in $out"
blood pkg fetch --frozen
blood check --frozen
blood lint --frozen --dead
blood test ridge parity qcheck qtla qtrace qir qwasm bundle --engine vm --frozen
distribution/build.sh
distribution/smoke.sh
export RIDGE_BIN="$ROOT/runs/ridge"
distribution/commands.sh
distribution/graphs.sh >"$out/graphs.tsv"
distribution/projection.sh >"$out/projection.tsv"
distribution/folds.sh >"$out/folds.tsv"
diff -u evidence/recursion/folds.tsv "$out/folds.tsv"
distribution/guarded-matrix.sh >"$out/encodings.tsv"
diff -u evidence/guarded/encodings.tsv "$out/encodings.tsv"
distribution/guarded.sh >"$out/guarded.tsv"
diff -u evidence/guarded/guarded.tsv <(LC_ALL=C sort "$out/guarded.tsv")
distribution/recursion.sh >"$out/recursion.tsv"
diff -u evidence/recursion/recursion.tsv <(head -1 "$out/recursion.tsv"; tail -n +2 "$out/recursion.tsv" | LC_ALL=C sort)
blood test ridge_rpc --engine native --frozen
(cd parity; blood build --frozen --release --opt 3 --lto full -o "$out/parity")
r="$out/run"
"$out/parity" sorted >"$out/sorted.tsv"
run_suite() {
  local result=0
  "$out/parity" "$@" || result=$?
  # cli and tutorial can differ from historical oracles. Check individual
  # rows with the semantic gate below. A harness failure stops immediately.
  if ((result > 1)); then exit "$result"; fi
}
distribution/signatures.sh "$out/exports" "$RIDGE_BIN"
run_suite signatures "$out/exports" >"$out/signatures.tsv"
# Preserve the declaration set and match flags. Fresh generic names may vary.
diff -u <(cut -f1,2,5 evidence/guarded/signatures.tsv) <(cut -f1,2,5 "$out/signatures.tsv")
run_suite cli evidence/cli.tsv "$RIDGE_BIN" "$ROOT/runs/audit/tla" "$r-cli" 90 >"$r-cli.tsv"
run_suite snowcat evidence/snowcat.tsv "$RIDGE_BIN" "$ROOT/runs/audit/tla" "$r-types" 8 >"$r-types.tsv"
run_suite docs evidence/current/docs.tsv "$RIDGE_BIN" "$ROOT/runs/audit" "$r-docs" 18 >"$r-docs.tsv"
(cd "$ROOT/runs/audit/tla/bin-search" && sha256sum -c "$ROOT/evidence/tutorial-v1.sha256")
run_suite tutorial evidence/current/tutorial.tsv "$RIDGE_BIN" "$ROOT/runs/audit/tla/bin-search" "$r-tut" 65 >"$r-tut.tsv"
for mode in regress explicit e2e matrix; do
  "$out/parity" "$mode" "$ROOT" "$RIDGE_BIN" "$r-$mode" >"$r-$mode.tsv"
done
"$out/parity" gate "$ROOT" "$r"
 "$out/parity" audit "$ROOT" "$RIDGE_BIN" "$ROOT/runs/audit/tla" "$r-cli" "$r-numbered" >"$r-numbered.tsv"
"$out/parity" engines "$ROOT" "$RIDGE_BIN" "$r-engines" >"$r-engines.tsv"
"$out/parity" cycles "$ROOT" "$RIDGE_BIN" "$r-cycles" >"$r-cycles.tsv"
"$out/parity" differential "$ROOT" "$RIDGE_BIN" "$r-differential" >"$r-differential.tsv"
(cd web; npm ci; npm run build:wasm; npm run build)
sed 's/^:8000 {/http:\/\/127.0.0.1:19825 {/' web/Caddyfile >"$out/Caddyfile"
tools/static/usr/bin/caddy run --config "$out/Caddyfile" >"$out/server.log" 2>&1 &
server=$!
trap 'kill "$server" 2>/dev/null || true' EXIT
export CHECK_URL=http://127.0.0.1:19825
curl -fsS --retry 5 --retry-connrefused "$CHECK_URL/" >/dev/null
(cd web; npm test; node screenshots.mts)
