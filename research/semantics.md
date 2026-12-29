# Deadlock, recursion and witness checks

## Reproduction

Use a provisioned checkout, the frozen dependencies in SETUP.md and fresh output directories. The parity executable is built from Blood. The two graph shards can run independently.

```bash
source env.sh
export RIDGE_BIN="$ROOT/runs/ridge"
(cd parity && blood build --release --frozen -o "$ROOT/runs/parity")
p="$ROOT/runs/parity"
d=$(mktemp -d "$ROOT/runs/semantics.XXXXXXXX")
"$p" graphs "$RIDGE_BIN" "$d/g0" 0 5120 >"$d/g0.tsv"
"$p" graphs "$RIDGE_BIN" "$d/g1" 5120 5120 >"$d/g1.tsv"
"$p" differential "$ROOT" "$RIDGE_BIN" "$d/engines" >"$d/engines.tsv"
distribution/guarded-matrix.sh
distribution/graphs.sh
# The frozen CLI suite includes deliberate differences from Apalache.
"$p" cli evidence/cli.tsv "$RIDGE_BIN" "$ROOT/runs/audit/tla" "$d/cli" 90 >"$d/cli.tsv" || test $? = 1
"$p" audit "$ROOT" "$RIDGE_BIN" "$ROOT/runs/audit/tla" "$d/cli" "$d/witnesses" >"$d/replay.tsv"
```

The audit returns nonzero for any unconfirmed witness. Use `semantic` in place of `differential` for the Ridge-only CI subset. The four-engine command checks Ridge's expected results and records each peer outcome independently. A peer failure to translate or evaluate a formula stays unresolved. A bounded pass alone gives no unbounded guarantee.

## Successor semantics

Across 29 checks Ridge matched 29 expected results. TLC and sTLA+ each matched 20 with nine unresolved. Apalache matched eight, reported no error on the mixed-frontier sink and left 20 unresolved. These cases intentionally stress differences between tools. They are unsuitable for estimating overall compatibility.

`ridge check --exact-deadlock --inv=Inv --length=4 corpus/BranchStop.tla` finds a reachable sink even while another branch continues. The compatibility default and Apalache can miss it. ENABLED uses a private successor independent of the chosen trace. A change requirement compares the value of the subscript before and after the action. The supported relational fragment includes finite choices and typed integer, Boolean, tuple and record successors. General transition generation still requires compilable Next actions.

The [generated suite](../evidence/semantics/graphs.tsv) checks 10,240 distinct four-node directed graphs against a separate Blood breadth-first search. Each specification also asserts ENABLED Next against its outgoing rows. Of these, 8,223 had no reachable sink and 2,017 had a deadlock. The oracle checks the start, every edge, terminal outdegree and shortest depth. This suite is separate from the [four-engine comparisons](../evidence/semantics/engines.tsv). Entries ending in -Finite replace the integer quantifier with an equivalent enumerable initial domain.

## Cost and symbolic coverage

FiniteGraphs fell to 105 guards at depth one. All four tools agreed on both checks, the explicit search retained 27 states, and both counterexamples replayed. The compiler tests a map predicate under each selector and eliminates incompatible cell choices before building products. It can discard unreachable prefixes before constructing sequence values. No source module names participate in these decisions.

The [optimized protocol rerun](../evidence/semantics/protocols.tsv) took 1.86 s and 204,396 KiB peak RSS for packet delay at depth three. The [previous run](upstream/results.tsv) took 18.27 s and 1,226,384 KiB. These are individual runs on the same VM with variable background load. The [controls](../evidence/semantics/controls.tsv) retain the earlier light-client replay assumptions described in [the study](upstream/README.md).

The matrix exercises oopsla19, arrays and funArrays. Fixed-layout product indices use extensional SMT array keys when supported. Other shapes still require guarded alternatives. Finite predecessor recursion covers inputs 0 through 100. Symbolic Nat recursion checks input 0 through 12. At 24 active calls Ridge requires the solver to exclude reachable truncation. An unrestricted Nat input to RecSymbol with --init=Wide returns inconclusive. Recursive completeness, arbitrary chooser domains and arbitrary nested array layouts remain open.

## Witness replay

The audit compares the logged depth to the state count and checks state indices when present. Replay constrains Init and each Next edge, checks history prefixes and checks action properties on the recorded transitions. It uses ITF loopStart when present. A changing auxiliary phase forces traversal of the cycle even for a one-state loop. The audit wraps the property in an implication whose premise follows from ReplaySpec, preventing TLC from extracting a safety invariant before reaching the loop. Both explicit engines reported the ProgressBox response violation and stopped reporting it when Tick was required on the stuttering edge.

The [validated rows](../evidence/semantics/replay.tsv) use CLI case IDs from [the manifest](../evidence/cli.tsv). Case 1839 has empty Init and no trace. This audit covers the first reported witness per command, including all ten temporal cases. It does not certify every secondary trace from --max-error. Five primary witnesses remain unconfirmed.

| CLI IDs | Reason |
|---|---|
| 1072, 1112 | HandshakeWithTypes quantifies over Nat |
| 2275 | Slicer5 primes variables in Init |
| 2365 | View quantifies over Int |
| 3079 | Bug3158 relies on the semantics of Apalache Gen |

Keep the unresolved cases visible until an independent semantics-preserving check is available.
