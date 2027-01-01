# Using Ridge

## Command line

[Install Ridge](../README.md#releases-and-upgrades) and run these examples from the repository root.

```sh
ridge typecheck corpus/MC3_TwoPhaseTyped.tla
ridge check --inv=TMCommittedEx --length=8 --out-dir="$(mktemp -d)" corpus/MC3_TwoPhaseTyped.tla
ridge check --temporal=FalseLiveness --length=6 --out-dir="$(mktemp -d)" corpus/TemporalPropsOverActions.tla
ridge fmt examples/NatCounter.tla
```

| Result | Meaning |
|---|---|
| 0 on a bounded invariant check | No violation through the reported depth |
| 12 with a trace | Inspect `violation.itf.json` in the output directory |
| 12 with empty Init | No initial state was found. Check the initial constraints. |
| Other | Read the diagnostic before drawing a conclusion |

A check without a property can establish a path without establishing deadlock freedom. Use `--exact-deadlock` where supported. See [coverage](../COVERAGE.md) for restrictions.

## Trace integrity

Both `replay` and `tracee` check the ITF variable header, any recorded frame indices and repeated parameters against the typed states. Standard `loop` points from the last state back to the indexed state. Ridge's older `#meta.loopStart` uses a duplicated endpoint and must close there. An ambiguous unmarked lasso needs an explicit target. Apalache monitor traces use the source of the first edge entering `__InLoop` and must match the saved variables. Set, map and record order has no effect on state equality.

Replay generates a constrained TLA+ module. A successful translation alone says nothing about reachability. Run that module with a model checker and confirm the named violation at the expected depth. The [independent regression suite](../research/independence/README.md) runs this check on both explicit engines.

## Scope and diagnostics

```sh
out=$(mktemp -d)
ridge check --ridge-result --relational --exact-deadlock --inv=Inv --length=3 --out-dir="$out" corpus/RelationalSteps.tla
cat "$out/result.json"
```

`--ridge-result` opts into a versioned JSON summary in a fresh output directory. Successful searches include the requested bound, reached depth, actual engine, property and deadlock mode. With multiple errors, the reported depth identifies the last recorded violation. Keep reading the CLI exit code. Use an absent or empty destination. Ridge publishes a structured check or simulation by renaming a private sibling directory. A conflicting run fails and cannot add traces to the winner. Invalid flags produce an invalid-input result when the target is available. I/O errors or process termination may prevent publication.

For a successful simulation, `reached` is the maximum sampled depth, `shortestRun` is the minimum and `exhaustedRuns` counts samples that stopped before the bound. A successful safety check with `frontierExhausted` set to true has ruled out any longer prefix. A simulation only describes the sampled paths.

| Verdict | Scope |
|---|---|
| bounded | No invariant violation through the checked bound |
| bounded-deadlock-free | Exact successor check without an invariant |
| no-lasso | No violating closed loop within the bound |
| inductive | A preservation certificate for the supported map predicate |
| path, prefix, sample | Reachability, constrained exploration or simulation only |
| deadlock, violation | Inspect the trace and the reported depth |
| empty-init | No initial states, no counterexample |
| unsupported, ill-typed, invalid-input, resource-limit, unknown, timeout, cancelled, inconclusive | No successful verification claim |

The default deadlock check can miss a terminal state while another branch continues. `--exact-deadlock` checks each reachable state for a successor through the final depth, including the initial state at bound zero. `--no-deadlock` disables the check. The last explicit mode controls the CLI request.

### Independent checking

Use `--independent` to check deadlocks as a separate exact obligation, even when an invariant fails first. It also enables simultaneous successor solving for a primed read before assignment. The default CLI retains the Apalache-style ordering rule. Use `--no-deadlock` to ask only about properties in either mode.

```sh
out=$(mktemp -d)
ridge check --independent --ridge-result --inv=Inv,CanMove --length=2 --out-dir="$out" research/independence/specs/PartialSink.tla
cat "$out/result.json"
```

This example exits 12. The state invariant holds through depth 2. `CanMove` fails at depth 0 and the deadlock row confirms the same sink. Read `obligations` for each answer. A failed solver call has no reached depth and subsequent unattempted properties are marked `not-run`. The top-level `deadlockVerdict` distinguishes a counterexample, a completed bounded check, an incomplete result, compatibility coverage (`not-exhaustive`) and a disabled check (`off`).

### Relational checks

Use `--relational` when a transition constrains a primed variable before assigning it. The native Z3 backend supports integers, Booleans, [integer sequences with symbolic lengths](../research/sized.md) and [structured successors](../research/structured.md#successors) such as records, tuples and collections with known generators. `ENABLED` uses its own successor. This mode excludes cvc5 and portfolio searches.

Try the command above with [RelationProduct.tla](../corpus/RelationProduct.tla) in place of `RelationalSteps.tla` and a fresh output directory. Both checks reach depth three. The first uses the scalar engine and the second uses the arena to constrain a sequence, set and function together.

For backend diagnostics, force `--ridge-engine=scalar`, `--ridge-engine=arena` or `--ridge-engine=packed` on a supported input. An inapplicable forced engine produces an error. For planning experiments, use `--representation=adaptive` or `--representation=threshold` separately. Inspect the actual engine in the summary.

The core accepts `--key=value`. The launcher also accepts separate values for known options. Set `--init`, `--next` and `--cinit` for alternative operators. Use a fresh output directory for each run. The [native bundle](../distribution/README.md) includes the solver and [RPC tools](../rpc/README.md).

For older specs, `--infer-missing` infers unannotated state variables from the checked expressions. Constants still need annotations. An unresolved variable is an error. Use `--features=no-rows` for nested square-bracket types and legacy records with different field sets. This checks shared field types and does not add fields to runtime values. Use the default strict mode for new specs.

## Browser editor

[Open Ridge](https://ranadeep.in/ridge/). Choose TLA+ or Quint and press Ctrl or Command + Enter. The languages share 11 lessons. Try Starvation and Round robin for temporal checks. Escape exits focus mode.

- Ridge checks symbolic prefixes. sTLA+ explores finite graphs with deadlock checking disabled. Both run locally in a worker with a 120-second limit.
- Quint accepts one self-contained module with `init`, `step` and a named property. The TLA+ tab displays the generated module. Results returns to the trace.
- Download drafts before leaving. A share link contains a compressed copy of the specification.

## Technical notes

The [browser module inventory](../modules/SHA256SUMS) matches the native package. The explicit backend keeps its standard Sequences and Bags and community Folds. Ridge checks bounded loops over Next. Explicit temporal exploration allows stuttering, which can change recurrence results.

The Blood core resolves sTLA+ XML, checks types and translates expressions into incremental Z3 queries. Scalar and structured programs can take different paths. See [design decisions](adr/README.md), [algorithm notes](../ALGORITHMS.md) and [experiments](../research/README.md).

For development, follow [setup](../SETUP.md) and [contribution guidance](../CONTRIBUTING.md). Pull requests and main run CI. Main deploys the editor to GitHub Pages. Version tags publish native alpha prereleases.

## Using more than one CPU core

Native Z3 runs default to one solver thread and one path at a time. Try one option per invocation.

```sh
ridge check --solver-threads=2 --inv=Coherent --length=12 research/SharedChoice.tla
ridge simulate --workers=2 --max-run=64 --length=12 --inv=Coherent research/SharedChoice.tla
ridge check --portfolio --profiling=true --out-dir="$(mktemp -d)" --inv=Coherent research/SharedChoice.tla
```

- `--solver-threads=N` sets both SAT and SMT thread counts. Use `--tuning-options=z3.sat.threads=2` or `--tuning-options=z3.smt.threads=2` to change one. Extra threads can make incremental queries slower.
- `--workers=N` batches simulation paths in seed order. The Blood pool determines actual concurrency. Only the coordinator writes traces. Sampling cannot establish safety.
- `--portfolio` races the adaptive and threshold plans for bounded state invariants. Each uses its own Z3 context. The first complete result wins. A losing solver call can delay shutdown. Ineligible expressions can give both workers the same default encoding.

Counts range from 1 to 64. Use one parallel mode at a time. These options target the native checker. The browser continues to run one solver per check.
