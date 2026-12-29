# Using Ridge

## Command line

Start with the [installation example](../README.md). From a checkout, run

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

The core accepts `--key=value`. The launcher also accepts separate values for known options. Set `--init`, `--next` and `--cinit` for alternative operators. Use a fresh output directory for each run. The [Linux bundle](../distribution/README.md) includes the solver and [RPC tools](../rpc/README.md).

For older specs, `--infer-missing` infers unannotated state variables from the checked expressions. Constants still need annotations. An unresolved variable is an error. Ridge accepts nested square-bracket record types. Use `--features=no-rows` for legacy records with different field sets. This checks shared field types and does not add fields to runtime values. Use the default strict mode for new specs.

## Browser editor

[Open Ridge](https://ranadeep.in/ridge/). Choose TLA+ or Quint and press Ctrl or Command + Enter. The languages share 11 lessons. Try Starvation and Round robin for temporal checks. Escape exits focus mode.

- Ridge checks symbolic prefixes. sTLA+ explores finite graphs with deadlock checking disabled. Both run locally in a worker with a 120-second limit.
- Quint accepts one self-contained module with `init`, `step` and a named property. The TLA+ tab displays the generated module. Results returns to the trace.
- Download drafts before leaving. A share link contains a compressed copy of the specification.

## Technical notes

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
