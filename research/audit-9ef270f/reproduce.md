# Reproduce the audit

Use a fresh Linux directory for each experiment. Run the first block at the repository root after [setup](../../SETUP.md). The optional parity command is part of this report. Use the **audited binary** from [run 52752662305](https://github.com/rnbguy/ridge/actions/runs/52752662305) or [alpha.3](https://github.com/rnbguy/ridge/releases/tag/v0.1.0-alpha.3) to reproduce the failures. Substitute the absolute path to the executable below.

```bash
source ./env.sh
data="$ROOT/research/audit-9ef270f"
evidence="$ROOT/evidence/audit-9ef270f"
bin=/absolute/path/to/ridge-linux-x86_64
work=$(mktemp -d)
(cd parity && blood build --frozen --release -o "$work/parity")
"$work/parity" findings "$data" "$bin" "$work/runs" >"$work/actual.tsv"
echo "$?"
diff -u "$evidence/findings.tsv" "$work/actual.tsv"
```

An exit of 1 is expected on the audited build. The test target is 0. The diff separately checks repeatability of the historical observations. Run in a shell without automatic exit on nonzero status. [expected.tsv](expected.tsv) encodes the semantics, independent of the recorded engine answers. It uses two steps with deadlocks disabled. The runner compares exit, bound, property, verdict and reached frame. For violations it checks the ITF length and contiguous indices. It does not evaluate arbitrary trace values or validate every transition. See the [audit](README.md) for value checks on the disputed models. A missing result or unsupported input cannot satisfy a bounded expectation.

## Reference runs

The [comparison file](../../evidence/audit-9ef270f/comparisons.tsv) records process exit codes. A 0 indicates command success, 12 a violation on these inputs, 120 a type rejection, 151 or 255 an input rejection here. `na` means no comparable command ran. For each configuration row, copy the indicated cfg under the module name in a new directory. Keep Idle.tla beside IdleMonitor.tla. Example for the missed transition override follows.

```bash
apa="$ROOT/tools/apalache/bin/apalache-mc"
tlc=(java -Xmx900m -XX:ActiveProcessorCount=2 -cp "$ROOT/tools/tla2tools-1.8.0.jar" tlc2.TLC)
mkdir "$work/override"
cd "$work/override"
cp "$data/fixtures/Override.tla" .
cp "$data/fixtures/StepSwap.cfg" Override.cfg
"$bin" check --no-deadlock --length=2 --config=Override.cfg Override.tla
"$apa" check --no-deadlock --length=2 --config=Override.cfg Override.tla
"${tlc[@]}" -workers 1 -deadlock Override
stla tlc -workers 1 -deadlock Override
"$bin" transpile --config=Override.cfg --output=Swap.vmt Override.tla
```

The emitted transition copies v_x_0 into v_x_1. To test it directly, prepend `(set-logic QF_LIA)` to a copy of Swap.vmt, append the following commands and use Z3 or cvc5 with incremental SMT-LIB input. The observed pair was sat, unsat. The replacement requires sat, sat.

```smt2
(assert ridge_init)
(assert ridge_trans)
(check-sat)
(assert (= v_x_1 1))
(check-sat)
```

For the flag rows, omit the configuration and run the two symbolic tools with the listed arguments. Use this same working directory for the remaining command blocks.

```bash
mkdir "$work/probes"
cd "$work/probes"
cp "$data"/fixtures/* .
cp "$ROOT/corpus/EnabledView.tla" .
"$bin" check --no-deadlock --length=2 --inv=Different Idle.tla
"$apa" check --no-deadlock --length=2 --inv=Different Idle.tla
"$apa" check --length=2 --inv=Different '--tuning-options=search.invariantFilter=1->.*' Idle.tla
"$apa" check --length=2 --inv=PrimeEq '--tuning-options=search.invariantFilter=1->.*' GenSeq.tla
"$apa" check --length=2 --inv=Diff '--tuning-options=search.invariantFilter=1->.*' GenSeq.tla
"${tlc[@]}" -workers 1 -deadlock -config Moved.cfg IdleMonitor
stla tlc -workers 1 -deadlock -config Moved.cfg IdleMonitor
```

## Explorer

Start `"$bin" server --port=19895 --server-type=explorer` in a separate terminal with the absolute binary path. Use the probes directory from above in the client terminal. The RPC server listens on loopback. Stop the test server after these requests.

```bash
audit_rpc() {
  jq -nc --arg method "$1" --argjson params "$2" \
    '{jsonrpc:"2.0",id:1,method:$method,params:$params}' |
    curl -fsS -H 'Content-Type: application/json' --data-binary @- http://127.0.0.1:19895/rpc
}
load=$(jq -nc --arg src "$(base64 -w0 Enabled.tla)" \
  '{sources:[$src],invariants:["Avail","Act","Safe"]}')
reply=$(audit_rpc loadSpec "$load")
jq '.result.specParameters' <<<"$reply"
sid=$(jq -er .result.sessionId <<<"$reply")
audit_rpc assumeTransition "$(jq -nc --arg sessionId "$sid" '{sessionId:$sessionId,transitionId:0}')"
audit_rpc nextStep "$(jq -nc --arg sessionId "$sid" '{sessionId:$sessionId}')"
for kind in STATE ACTION; do
  audit_rpc checkInvariant "$(jq -nc --arg sessionId "$sid" --arg kind "$kind" \
    '{sessionId:$sessionId,kind:$kind,invariantId:0}')"
done
```

Expect two state slots (Avail, Safe) and one action slot (Act). On the audited binary, the counts were 1 and 2. STATE 0 returned SATISFIED and ACTION 0 returned VIOLATED at x = 0. The direct CLI cases Available and AvailableRel are controls.

## Terminal states, replay and output handling

```bash
"$apa" test Terminal.tla Init Next After
"$bin" test Terminal.tla Init Next After --out-dir=terminal
"$bin" simulate --ridge-result --no-deadlock --inv=C --max-run=3 --length=3 --out-dir=sim Terminal.tla
"$bin" simulate --ridge-result --no-deadlock --inv=C --max-run=2 --length=3 --output-traces=true --out-dir=traces Terminal.tla
"$bin" check --ridge-result --no-deadlock --inv=C --smt-solver=cvc5 --length=2 --out-dir=cvc Terminal.tla
"$bin" replay --trace="$evidence/tag-record.itf.json" --inv=Inv Label.tla >Replay.tla
printf 'INIT ReplayInit\nNEXT ReplayNext\nINVARIANT Witness\n' >Replay.cfg
"${tlc[@]}" -workers 1 -deadlock Replay
stla tlc -workers 1 -deadlock Replay
printf '%s\n' '{"vars":["x"],"states":[{"x":true}]}' >wrong.itf.json
"$bin" tracee Enabled.tla wrong.itf.json x --output=wrong.json
"$bin" check --ridge-result --no-deadlock --length=2 --inv=Inv --out-dir=native EnabledView.tla
"$bin" typecheck --output=typed.json EnabledView.tla
"$bin" check --ridge-result --no-deadlock --length=2 --inv=Inv --out-dir=imported typed.json
for inv in Safe Avail; do
  "$bin" check --ridge-result --no-deadlock --length=2 --inv="$inv" --out-dir=shared Enabled.tla
done
cat shared/result.json shared/violation.itf.json
```

## Broader evidence

- The [mode sweep](../../evidence/audit-9ef270f/roundtrip.tsv) selected top-level `corpus/*.tla` and `examples/*.tla` files with column-zero definitions of Init, Next and Inv followed by optional spaces and `==`. Run the native command above on each source, then add one of `--ridge-engine=arena`, `--smt-encoding=arrays`, `--smt-encoding=funArrays`, `--relational` or `--smt-solver=cvc5`. Export and recheck as above. Use fresh output directories and `timeout -k 2 8` on each process. Cells give exit/verdict/reached or a bare exit if the result file is absent. 124 means timeout. Export is status only. The JSON column is na when no IR was written.
- To reproduce the gate mutation, extract the `accept-*.tsv` files from the audited CI run into a temporary directory. In a copy of accept-cli.tsv change only `Depth 10` to `Depth 0` on ID 633. Run `"$work/parity" gate "$ROOT" /absolute/path/to/copy/accept`. The prefix must omit the final hyphen.
- For the browser, serve the Pages artifact under `/ridge/` on localhost. Use each of the two backends at bound 2 with PackageOption/Inv, GenSeq/PrimeEq, Product/Inv, Shadow/Ok, Terminal/C, the Quint counter/inv, discard/inv and Obligations/Returns. Use temporal mode only for Returns. The audit sent each request to a fresh `dist/bridge.js` worker with preview disabled.
