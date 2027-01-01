# Independent model checks

CI checks 83 property decisions on 35 modules. The [Blood regressions](code/regressions.blood) pin 11 disagreements with Apalache 0.63.0 and 17 additional controls. The [matrix](matrix.txt) supplies the other 55. Each expectation follows from the model. The required depth is the check bound for a pass and the first violating step for a failure. Three additional modules exercise loops and partial deadlocks.

## Running the suite

Follow the [repository setup](../../SETUP.md), including `distribution/bootstrap.sh --oracles`. From a provisioned Linux checkout with a built Ridge executable, run

```bash
source env.sh
export JVM_ARGS='-Xmx1000m -XX:ActiveProcessorCount=2'
export JVM_GC_ARGS='-XX:+UseSerialGC'
work=$(mktemp -d "$ROOT/runs/independent.XXXXXXXX")
cd research/independence
(cd code && blood build --release -o "$work/models")
"$work/models" gate "$ROOT" "$ROOT/runs/ridge" "$work/cases" >"$work/gate.tsv"
"$work/models" grid "$ROOT" "$ROOT/runs/ridge" "$work/grid" >"$work/grid.tsv"
"$work/models" explicit "$ROOT" "$ROOT/runs/ridge" "$work/explicit" >"$work/explicit.tsv"
"$work/models" replay "$ROOT" "$ROOT/runs/ridge" "$work/cases" >"$work/replay.tsv"
"$work/models" controls "$ROOT" "$ROOT/runs/ridge" "$work/controls" >"$work/controls.tsv"
```

These are the independent checks in [acceptance](../../distribution/acceptance.sh). Each command takes a fresh output directory except `replay`, which reads the traces from `gate` or `compare`. Four additional commands narrow the run or investigate the reference.

```bash
"$work/models" regress "$ROOT" "$ROOT/runs/ridge" "$work/focused" >"$work/focused.tsv"
"$work/models" references "$ROOT" "$ROOT/runs/ridge" "$work/refs" >"$work/refs.tsv"
"$work/models" project "$ROOT" "$ROOT/runs/ridge" "$work/projection" >"$work/projection.tsv"
"$work/models" compare "$ROOT" "$ROOT/runs/ridge" "$work/full" >"$work/comparison.tsv"
```

- `regress` runs the focused 90 Ridge checks, including 39 for the original 11. `gate` includes them in 220 checks across default, arrays, funArrays and relational modes. Alternate CLI options can share an implementation.
- `gate` checks the property, scope, bound, verdict, exit code, first bad depth and witness presence. `replay` requires TLC and sTLA+ to violate the generated `Witness` predicate at the recorded index for each of the 102 counterexamples. These safety checks use `--independent --no-deadlock`. The controls check deadlocks separately.
- `explicit` checks the focused models directly with TLC and sTLA+. `references` adds three Apalache encodings. `compare` runs the full matrix with each row's specified engines. The reference columns record disagreements and diagnostics separately. A reference disagreement cannot change a Ridge expectation.
- `grid` checks individual assignments and projected views. `project` diagnoses the pinned Apalache debug output with Z3. Only the Ridge and explicit checks are CI requirements. An upstream fix should leave the regression expectations unchanged.

## Eleven original disagreements

The initial Ridge build at [8a39238](https://github.com/rnbguy/ridge/commit/8a3923853b61cd270768a4c6f388dc2454818986) decided 54 of 66 primary checks in the original suite. The following 11 properties received opposite decisions from the pinned Apalache 0.63.0 default checker and the model. A pass here means the property holds through the specified bound.

| Model | Must pass | Must fail at depth zero | Reason |
|---|---|---|---|
| [BranchConst](specs/BranchConst.tla) | Link | Small | Only (3,0) and (7,1) satisfy the parameter constraint. The second pair refutes Small. |
| [EmptyArrow](specs/EmptyArrow.tla) | FromEmpty, IntoEmpty | Different, Nonempty | There is one map from the empty domain and no map from a nonempty domain into the empty range. |
| [InfiniteCarrier](specs/InfiniteCarrier.tla) | Good | Bad | Int and Nat are both infinite. |
| [SignedCalc](specs/SignedCalc.tla) | Floor | Trunc | Euclidean division gives −7 = 3 × (−3) + 2. |
| [Extensional](specs/Extensional.tla) | Good | | Both CHOOSE predicates select from the same nonempty witness set for each x. |

Ridge and Apalache use `--cinit=ChooseParams` for BranchConst. TLC and sTLA+ each evaluate all four concrete parameter pairs, including the two illegal combinations, then check both properties at both legal pairs. These eight checks replace two symbolic properties for each explicit engine. A constant-false invariant can produce exit 151. Only the exact named constant-false diagnostic counts as a violation in this case. It supplies no trace, so the pinned witness is also replayed.

### Focused results

The table covers the 28 focused properties plus the concrete parameter substitutions. It describes these versions and inputs. It does not imply a count of distinct upstream defects.

| Checker | Agreed | Opposite | Unresolved |
|---|---:|---:|---:|
| Ridge, all requested configurations | 90 | 0 | 0 |
| TLC 1.8.0 (7695719) | 34 | 0 | 0 |
| sTLA+ 1.37.0 (7c00e6c) | 34 | 0 | 0 |
| Apalache 0.63.0 default | 10 | 15 | 3 |
| Apalache 0.63.0 arrays | 13 | 12 | 3 |
| Apalache 0.63.0 funArrays | 10 | 15 | 3 |

We also ran the original properties against [Apalache 00d67b0](https://github.com/apalache-mc/apalache/commit/00d67b025659179d93d7c5fc244863e7e5c7a06b) from [upstream CI](https://github.com/apalache-mc/apalache/actions/runs/52604050838). Its default encoding agrees on both SignedCalc properties. The other nine original disagreements remain. The solver projection below gave identical counts on that revision and 0.63.0.

Apalache 0.63.0 declines to expand the function spaces in AliasSize, GuardedSize and Keys. Inspect each run's stdout and stderr for diagnostics. The [full matrix](matrix.txt) includes additional symbolic parameters and successor orders outside the focused explicit checks.

## Function-space equality

The [one-state control](specs/ArrowPair.tla) compares two different singleton spaces. The only possible maps send 0 to different values.

```tla
Equal   == [{0} -> {0}] = [{0} -> {1}]
Unequal == [{0} -> {0}] # [{0} -> {1}]
```

Apalache 0.63.0 with `--smt-encoding=arrays` reports no violation for either property. The other Apalache modes, Ridge, TLC and sTLA+ reject Equal and accept Unequal. Both domains and ranges are nonempty, so this example isolates a second problem beyond the empty-factor rule.

[ArrowGrid](specs/ArrowGrid.tla) chooses four independent subsets of {0,1}. The [Blood oracle](code/grid.blood) represents each candidate map as two ternary digits, one per key, denoting absence, image 0 or image 1. It enumerates graphs and compares the resulting collections for all 4⁴ assignments. Of these, 16 have identical factors, 12 additional pairs both contain just the empty map, and 6 additional pairs are both empty. That gives 34 equal and 222 unequal pairs.

For each of `oopsla19`, `arrays` and `funArrays`, the gate requests up to 257 counterexamples for both polarities. It decodes the ITF assignments, rejects duplicates, checks the polarity against graph enumeration, and requires complete coverage. Equal must have 222 counterexamples and Unequal must have 34. TLC and sTLA+ also exhaust all 256 states for both laws.

The gate repeats the complete partition for two initializers. `Init` uses concrete subsets. `SymbolicInit` chooses an integer k in 0..1 and draws each subset from {k,1}. When k = 0, every assignment is available. When k = 1, the keys alias and all visible assignments are duplicates. Projecting away k must give the same 256 distinct assignments. This second check exercises symbolic integer keys even if the first grid can use concrete enumeration.

### What the solver sees

The [projection experiment](code/projection.blood) takes the original SMT log up to the end of Apalache's equality rewrite, before asserting a polarity. It identifies the eight membership bits and the result from solver metadata. Each row uses 256 checks before constructing equality and two checks per assignment afterwards. Excluded means both polarities were unsatisfiable. Wrong counts surviving assignments with the opposite answer to graph enumeration.

| Encoding or diagnostic change | Initially feasible | Equal | Unequal | Excluded | Wrong |
|---|---:|---:|---:|---:|---:|
| oopsla19 | 256 | 16 | 240 | 0 | 18 |
| arrays | 256 | 16 | 0 | 240 | 0 |
| funArrays | 256 | 16 | 240 | 0 | 18 |
| arrays with the second array freed | 256 | 16 | 240 | 0 | 18 |
| arrays with the empty-factor rule corrected | 256 | 34 | 0 | 222 | 0 |
| arrays with both changes | 256 | 34 | 222 | 0 | 0 |

[Array initialization](https://github.com/apalache-mc/apalache/blob/67b8ec69d8b3d702ed9afcf6a4a086fe0ab3cb5f/tla-bmcmt/src/main/scala/at/forsyte/apalache/tla/bmcmt/smt/Z3SolverContext.scala#L219-L236) sets both function-space arrays to the same constant. [mkFunSetEq](https://github.com/apalache-mc/apalache/blob/67b8ec69d8b3d702ed9afcf6a4a086fe0ab3cb5f/tla-bmcmt/src/main/scala/at/forsyte/apalache/tla/bmcmt/LazyEquality.scala#L268-L281) equates equality of those cells with equality of both factors. In combination these constraints force the factors to agree. The last three rows change copies of the SMT log only. `free` removes the assertion equating the two arrays. `law` adds both empty-factor cases to the equivalence. The experiment leaves Apalache itself unchanged. The diagnostic depends on its debug format and isolates this expression only.

### Ridge controls

[ArrowTerms](specs/ArrowTerms.tla) and [ArrowImage](specs/ArrowImage.tla) give TLC and sTLA+ finite generators. The symbolic initializers use an integer constrained to 0..1 and, for ArrowImage, integer images constrained to 0..1 on each active key. These have the same two and three legal states as their finite counterparts.

- Direct comparisons use [extensional equality](../../checker/spaces.blood) over the factors. An empty domain removes any dependence on the range. Two nonempty domains with empty ranges both give the empty space. The formula can return either truth value without asserting the equality.
- When a filter or cardinality needs concrete maps, each distinct active key contributes one image. At x = 0, {0,x} has one key. The function space into {0,1} contains two maps. At x = 1 it contains four.
- When D is empty, the only function with domain D is the empty map. A disabled membership condition must never appear as an ITF key. The [view check](../../checker/view.blood) requires all three legal (x,f) pairs, and only two results with x alone visible. It also checks the actual domain and image of every map.

These are exhaustive checks on small carriers. Larger products remain subject to the checker's enumeration budget.

## What the controls protect

- **R14–R16** The ITF [loop field](https://apalache-mc.org/docs/adr/015adr-trace.html) can point to any state in the list. An extra return edge is essential when the final state differs from the target. For a Ridge duplicate endpoint or an Apalache saved state, the closing edge is already present. A rising `__InLoop` saves its source. The [fixtures](traces) include open and single-state loops, repeated equal states with different targets, reordered maps and sets, changed payloads, conflicting targets and inconsistent headers. The two explicit checkers distinguish a valid recurrence from a counterexample.
- **R17** The checker orders mandatory constant definitions by their free declaration identities after lowering. Residual relations remain in the initial constraints, with stable parameters. Independent traces include supported closed definitions. A changed constant, a different edge and an unsatisfiable assumption have separate tests.
- **R18** Two subsets of eight elements can generate 65,536 pairs. The planner uses their carrier sizes and dependencies to choose guarded membership before building the product. Run `--profiling` to see the estimate. The safety result and first violating depth must survive adding idle state or an idempotent write.
- **R19–R20** The separate exact deadlock check and `ENABLED Next` agree on the partial sink. A finite sequence is checked element by element, or over active indices in the symbolic array representation. Only recognized infinite carriers are simplified. Enumeration of arbitrary infinite sets remains unsupported.
- **Result integrity** Tests cover a reused result directory, incomplete and sampled searches, one outcome per property, a solver signal with buffered output, and profiling when a later property supplies the trace. An interrupted or unsupported search cannot establish a bounded pass.

The [compatibility gate](../../parity/gate.blood) continues to use its original upstream expectations. This suite is an additional criterion for the covered cases. It does not establish full Apalache parity or unbounded correctness.
