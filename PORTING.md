# Differential checks from source

Use Apalache 0.63.0 (67b8ec6) as the oracle. The manifests in evidence/ are frozen. Keep the upstream case IDs, examples, failing cases and all expected statuses. The runner checks the total and exits nonzero for mismatches. Do not update expectations from candidate output. Review the case ID set as well as the count. As in [Bun's port](https://bun.com/blog/bun-in-rust), check that tests actually executed before treating green results as evidence.

## Reproduce

Run from the installed checkout. The runs/audit/tla holds the upstream fixture tree. Toolchains and generated binaries are external to Git. Use separate fresh result directories. The CLI and tutorial comparisons exit 1 when mismatches remain. Run each command even when another suite fails.

```bash
source ./env.sh
export PATH="$ROOT/tools/jre/bin:$ROOT/tools/browser/bin:$PATH"
export PYTHONPATH="$ROOT/tools/browser"
run=$(mktemp -d "$ROOT/runs/comparison.XXXXXX")
(cd checker && blood check && blood lint && blood test ridge --engine vm --frozen && blood build --frozen --release --opt 3 --lto full -o "$run/native")
(cd parity && blood check && blood lint && blood test parity --engine vm --frozen && blood build --frozen --release --opt 3 --lto full -o "$run/parity")
(cd web && npm test)
"$run/parity" snowcat evidence/snowcat.tsv "$run/native" "$ROOT/runs/audit/tla" "$run/types" 8 >"$run/types.tsv"
"$run/parity" cli evidence/cli.tsv "$run/native" "$ROOT/runs/audit/tla" "$run/cli" 50 >"$run/cli.tsv"
"$run/parity" docs evidence/current/docs.tsv "$run/native" "$ROOT/runs/audit" "$run/docs" 18 >"$run/docs.tsv"
"$run/parity" tutorial evidence/current/tutorial.tsv "$run/native" "$ROOT/runs/audit/tla/bin-search" "$run/tutorial" 30 >"$run/tutorial.tsv"
"$run/parity" explicit "$ROOT" "$run/native" "$run/explicit" >"$run/explicit.tsv"
"$run/parity" regress "$ROOT" "$run/native" "$run/regress" >"$run/regress.tsv"
"$run/parity" e2e "$ROOT" "$run/native" "$run/replay" >"$run/replay.tsv"
"$run/parity" bench "$ROOT" "$run/native" "$run/timing" >"$run/timing.tsv"
JVM_ARGS='-XX:TieredStopAtLevel=1 -Xmx900m' "$run/parity" cli evidence/cli.tsv "$ROOT/tools/apalache/bin/apalache-mc" "$ROOT/runs/audit/tla" "$run/oracle" 150 >"$run/oracle.tsv"
```

For the explicit suite, use the [TLC v1.8.0 release](https://github.com/tlaplus/tlaplus/releases/tag/v1.8.0) (revision 209da27) at tools/tla2tools-1.8.0.jar with SHA-256 649f217632db06cd5ae2f6e4fc82a0ea0872e6471f7b6b59fe19a3e02db5abdf. The replay and benchmark suites use the TLC bundled with Apalache.

Run timings alone with JVM_ARGS and JVM_GC_ARGS unset. The browser test requires the rebuilt site on port 8000 and installed Playwright Chromium. See README for the WASM build.

## How to triage

1. Compare exit statuses, then read stdout and stderr in the per-case directories. Status 124 is a timeout. Distinguish invalid inputs, internal failures, unsupported features and empty frontiers. Check the original module resolution before changing type inference.
2. For status 12 inspect ITF states, property, loop closure and depth. A state count of zero cannot witness a path. Multiple-error searches can pick different first or last violations. Compare distinct projected values as well as counts.
3. For deterministic cases compare the projected trace exactly. For nondeterministic cases pin each reported path to the source Init and Next, then check the property independently. The six e2e cases run traces from both implementations through both TLC engines. The liveness case requires a temporal violation and back edge.
4. Minimize new failures, add a Blood regression, rerun the original case and its negative control, then run all suites. Keep web host changes in strict TypeScript. Never use a reference checker as a runtime fallback.

## Current compatibility work

See measurements and [coverage](COVERAGE.md). Use the third column of each execution table for the actual status. The tutorial now has a longer reference run. From the same checkout and shell as above, run the following for a new comparison and browser screenshots.

```bash
"$run/parity" tutorial evidence/current/tutorial.tsv "$ROOT/tools/apalache/bin/apalache-mc" "$ROOT/runs/audit/tla/bin-search" "$run/tutorial-reference" 90 >"$run/tutorial-reference.tsv"
(cd web && node screenshots.mts)
```

The native lessons are the 11 modules listed in web/index.html. For each, use the data-tla property, state invariant by default or temporal when specified. The symbolic bound is 10. For TLC, set INIT Init, NEXT Next and either PROPERTY or INVARIANT, disable deadlock checking and use one worker.
