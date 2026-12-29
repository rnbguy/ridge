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

## Browser editor

[Open Ridge](https://ranadeep.in/ridge/). Choose TLA+ or Quint and press Ctrl or Command + Enter. The languages share 11 lessons. Try Starvation and Round robin for temporal checks. Escape exits focus mode.

- Ridge checks symbolic prefixes. sTLA+ explores finite graphs with deadlock checking disabled. Both run locally in a worker with a 120-second limit.
- Quint accepts one self-contained module with `init`, `step` and a named property. The TLA+ tab displays the generated module. Results returns to the trace.
- Download drafts before leaving. A share link contains a compressed copy of the specification.

## Technical notes

The Blood core resolves sTLA+ XML, checks types and translates expressions into incremental Z3 queries. Scalar and structured programs can take different paths. See [design decisions](adr/README.md), [algorithm notes](../ALGORITHMS.md) and [experiments](../research/README.md).

For development, follow [setup](../SETUP.md) and [contribution guidance](../CONTRIBUTING.md). Pull requests and main run CI. Main deploys the editor to GitHub Pages. Version tags publish Linux alpha prereleases.
