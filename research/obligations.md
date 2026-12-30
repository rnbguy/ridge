# Testing the property scheduler

A state invariant must hold at Init and at each successor, including the last frame. An action property first applies to the edge ending at frame one. Simplifying an action into a constant cannot move that check to frame zero. Combining both expressions as one action could previously hide an initial or final state violation.

## Executable oracle

[Schedule.tla](../corpus/models/Schedule.tla) follows the first bad frame and checks it against an independently expanded expression for bounds 0 through 2. A second monitor skips Init and checks the source of each edge. TLC, Apalache 0.63.0, sTLA+ and Ridge must accept the correct monitor and find a violation of the mutant. The model has 72 initial states and 216 reachable states, covering all four deterministic total transitions on two values, both starting values, three state predicates and three action predicates.

The [Blood runner](../parity/schedule.blood) reads the TLC state dump, rejects missing or repeated scenarios, emits concrete TLA+ machines, checks each property order and compares process status, verdict, depth, ITF indices and values. The previous binary at 200e552 failed 176 of 432 trials on verdict, depth and witness checks. The updated package passed 432. The runner also compares both individual results against TLC states with one predicate made vacuous. Allowing all edges isolates the state predicate. Forbidding the unreachable value two isolates the edge predicate. This checks 864 outcomes, including cases in which an earlier failure masks a second one. The witness metadata must identify the selected property and level. The [metamorphic suite](../parity/metamorphic.blood) went from 33 failures to zero across 72 checks including multiple encodings, configuration, typed IR, sequence lowering and lasso metadata.

Run on the provisioned Linux workspace from [setup](../SETUP.md) with the pinned Blood, sTLA+, JVM, Apalache and TLC tools installed.

    source env.sh
    distribution/build.sh
    (cd parity && blood build --frozen --release -o "$ROOT/runs/parity")
    work=$(mktemp -d "$ROOT/runs/obligations.XXXXXXXX")
    for mode in metamorphic schedule finite; do
      runs/parity "$mode" "$ROOT" "$ROOT/runs/ridge" "$work/$mode" >"$work/$mode.tsv" || exit 1
    done

CI runs these tests plus the application, tutorial and numbered witness gates via [acceptance.sh](../distribution/acceptance.sh). Raw CLI inputs come from the pinned test directory. Replay uses a separate copy with helper modules available to both explicit engines. For the three explicit views, the audit compares serialized projected histories within each command (37, 20 and 10). Alternate orderings of extensionally equal sets or maps may still evade this check.

## Request contract

    runs/ridge check --no-deadlock --ridge-result --length=2 \
      --inv=Range,Act --temporal=Returns,Live corpus/Obligations.tla

In TLC configuration files the names following INVARIANT, INVARIANTS, PROPERTY or PROPERTIES may span several lines. CLI options override the corresponding configuration key. Both lists survive. Each property gets its own check, with action level identified before sequence lowering. This costs a separate solve per property. The selected trace has the smallest reported depth, with invariants first and list order breaking ties. Inspect the obligations array in result.json for the level, engine, reached depth and verdict of each completed obligation. The top-level verdict describes the selected check. Multi-property witnesses carry ridgeProperty and ridgeLevel for replay. Multiple properties with simulation, prefix selection, multi-error enumeration or trace enumeration are unsupported.

Source checks validate root declarations before selecting properties. This catches unused ill-typed operators. Arbitrary unused serialized IR and all nested local definitions remain outside that guarantee. The package now carries Option and Variants from the pinned Apalache source. The build verifies [module checksums](../modules/SHA256SUMS).

## Comparing semantics

Apalache reproduced the mixed-invariant failure, the two CLI and JSON combinations and the unused type error. For the alternating machine, an execution that stutters forever at one refutes Returns. With weak fairness on Next and the stuttering specification, TLC, sTLA+ and Ridge agree that Returns holds and Live fails. A bounded search for lassos gives a different guarantee from exhaustive finite exploration.

With explicit Init and Next, the alternating machine closes a loop at frame 2. For --inv=Range with either --temporal=Live or --temporal=Returns,Live and deadlocks off, Ridge reports the valid 0,1,0 witness at length 2. Apalache 0.63.0 reports no error at length 2 and a violation at lengths 3 and 4. Keep this bound difference visible when comparing the two.

The [37 controls](../evidence/semantics/finite-controls.tsv) cover the entries in the [historical matrix](../evidence/semantics/polynomial.tsv) without an agreeing external run. Ridge checks the original input. TLC and sTLA+ check the corresponding [finite restrictions](../corpus/controls/controls.txt). Agreement on a restriction leaves the general infinite case open. Preserve the raw outcomes when reporting compatibility.
