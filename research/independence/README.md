# Independent model checks

The [matrix](matrix.txt) gives 66 property decisions on 31 modules. Each group starts with a reason derived from the model. The last column is the required depth, either the bound or the first violation. The suite also uses three focused modules for loops and partial deadlocks. These small counterexamples and controls cover specific semantics. Other TLA+ specifications may behave differently.

## Running the suite

Start with the [repository setup](../../SETUP.md), including `distribution/bootstrap.sh --oracles`. Run the following in a provisioned Linux checkout with a built Ridge executable.

```bash
source env.sh
export JVM_ARGS='-Xmx850m -XX:ActiveProcessorCount=2'
export JVM_GC_ARGS='-XX:+UseSerialGC'
work=$(mktemp -d "$ROOT/runs/independent.XXXXXXXX")
cd research/independence
(cd code && blood build --release -o "$work/models")
"$work/models" compare "$ROOT" "$ROOT/runs/ridge" "$work/cases" >"$work/comparison.tsv"
"$work/models" replay "$ROOT" "$ROOT/runs/ridge" "$work/cases" >"$work/replay.tsv"
"$work/models" controls "$ROOT" "$ROOT/runs/ridge" "$work/controls" >"$work/controls.tsv"
```

`gate` runs the Ridge columns of `compare`. CI uses it together with `replay` and `controls`. Each check gets a clean output directory. A missing result, wrong scope, changed first bad depth, unexpected trace or missing witness fails the gate. The replay step requires both explicit engines to reach a violation of the generated `Witness` predicate at the recorded index. The comparison records reference disagreements independently of Ridge's return status. Known reference diagnostics stay unresolved. Review the raw stdout and stderr in the run directories before interpreting disagreements.

## Results and scope

The initial Ridge build at [8a39238](https://github.com/rnbguy/ridge/commit/8a3923853b61cd270768a4c6f388dc2454818986) decided 54 of 66 primary checks. The new Ridge runs use `--independent --no-deadlock` to isolate the requested safety property. The controls check deadlocks separately. Alternate encodings request CLI options, and some tasks use the same underlying representation. The 159 Ridge calls contain 77 failing property instances.

| Checker and mode | Agreed | Opposite decision | Unresolved |
|---|---:|---:|---:|
| Ridge independent | 66 | 0 | 0 |
| Ridge arrays | 39 | 0 | 0 |
| Ridge funArrays | 15 | 0 | 0 |
| Ridge relational | 39 | 0 | 0 |
| Apalache 0.63.0 | 40 | 11 | 15 |
| Apalache arrays | 21 | 5 | 13 |
| TLC 1.8.0 | 51 | 0 | 3 |
| sTLA+ 1.37.0 | 51 | 0 | 3 |

The explicit comparisons exclude 12 symbolic parameter checks. TLC and sTLA+ diagnose a constant-false invariant without a numbered path and reject the read-before-binding order in both WideSwap checks. A constrained replay supplies the actual state assignments. This lets both tools check the resulting witnesses. The 11 opposite primary Apalache decisions concern conditional parameters, empty function spaces, finiteness of integer carriers, signed arithmetic and equivalent CHOOSE predicates. These are disagreements on these inputs. The count alone cannot identify the cause in the reference implementation.

## What the controls protect

- **R14–R16** The ITF [loop field](https://apalache-mc.org/docs/adr/015adr-trace.html) can point to any state in the list. An extra return edge is essential when the final state differs from the target. For a Ridge duplicate endpoint or an Apalache saved state, the closing edge is already present. A rising `__InLoop` saves its source. The [fixtures](traces) include open and single-state loops, repeated equal states with different targets, reordered maps and sets, changed payloads, conflicting targets and inconsistent headers. The two explicit checkers distinguish a valid recurrence from a counterexample.
- **R17** The checker orders mandatory constant definitions by their free declaration identities after lowering. Residual relations remain in the initial constraints, with stable parameters. Independent traces include supported closed definitions. A changed constant, a different edge and an unsatisfiable assumption have separate tests.
- **R18** Two subsets of eight elements can generate 65,536 pairs. The planner uses their carrier sizes and dependencies to choose guarded membership before building the product. Run `--profiling` to see the estimate. The safety result and first violating depth must survive adding idle state or an idempotent write.
- **R19–R20** The separate exact deadlock check and `ENABLED Next` agree on the partial sink. A finite sequence is checked element by element, or over active indices in the symbolic array representation. Only recognized infinite carriers are simplified. Enumeration of arbitrary infinite sets remains unsupported.
- **Result integrity** Tests cover a reused result directory, incomplete and sampled searches, one outcome per property, a solver signal with buffered output, and profiling when a later property supplies the trace. An interrupted or unsupported search cannot establish a bounded pass.

The [compatibility gate](../../parity/gate.blood) continues to use its original upstream expectations. This suite is an additional criterion for the covered cases. It does not establish full Apalache parity or unbounded correctness.
