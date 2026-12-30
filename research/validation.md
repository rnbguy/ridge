# Checking Ridge independently of Apalache

The initial [parity plan](../docs/parity-plan.md) identified two problems with the previous evidence. The tutorial gate accepted opposite verdicts after some historical timeouts. The trace audit followed only the path printed by the CLI. This report describes the follow-up at [c6486ab](https://github.com/rnbguy/ridge/commit/c6486ab).

## The gate

[The policy file](../evidence/expectations-v1.tsv) records suite, case ID, historical exit, required exit, reported depth, evidence class and exact command, in that order. The ordinary expectation is agreement with the historical exit status. The exceptions distinguish extensions, a total-function disagreement, adjudicated binary-search cases and other bounded observations. Preserve the reference timeouts in the original manifests.

The gate runs the independent sorted-search oracle. Each of three variants covers 357,760 ordered classes. Versions 5 and 9 complete without an invalid read, in at most eight steps. Version 7 has 66,074 classes with invalid reads. The policy binds these results to the sorted postcondition, with successful checks through ten and a violation at two for the negative control. Changing the two successful rows to status 12 now fails the gate. The full distribution run verifies the [tutorial source checksums](../evidence/tutorial-v1.sha256) before running them.

The other bounded observations are regression expectations. They do not resolve every timeout independently. A green gate also cannot establish that the diagnostics, types or all outputs match the reference.

## Witness accounting

[Numbered replay](../evidence/semantics/numbered.tsv) has two rows per numbered file. The first field is the CLI case ID followed by the file ordinal. The unnumbered alias must equal the last numbered trace. The auditor checks file count, state count, optional indices, final reported depth and temporal loop metadata. It tests the original module first. Cases 2365, 2376 and 2744 contribute 37, 20 and 10 witnesses. Empty Init in 1839 is separate. A corrupted alias was rejected.

| Replay mode | Files | What was checked |
|---|---:|---|
| original | 71 | Constrained Init, edges and violation with the original definitions |
| positive-choices | 39 | For positive existential actions on these inputs, try integers from the trace and their pairwise differences. Keep Nat candidates nonnegative. Replay each edge with a separate module instance. |
| initial-frame | 1 | Interpret primed variables in Init in the same initial frame by demanding an unchanged successor satisfying Init |
| empty-function-generator | 1 | Check the typed empty finite function as a legal choice of a positive-size function generator. The TLC helper stub produces an empty set instead. |

Both TLC and sTLA+ validated all 112 numbered witnesses under those interpretations. The 48 aliases do not count as additional witnesses. For the two handshake deadlocks, **the terminal check is against the original unrestricted Next**. Positive witnesses suffice for intermediate enabledness. Exhausting the candidate set never establishes deadlock. In the stored terminal states both parties are established and all four action guards are false.

These adaptations are limited to the supported source shapes. The positive-choice adapter uses textual recognition of existential bounds. A separate check of the expanded action DAG requires each infinite existential to occur in a positive position under conjunction, disjunction or another existential body. It rejects negated and mixed-polarity uses. New source shapes still need review. The two dialect interpretations are recorded separately from literal TLC semantics. Agreement of the two explicit tools is not an independent proof of the adaptations. The audit covers the Ridge CLI snapshot. It does not certify every possible Apalache trace or that view enumeration is complete.

## Checking the checker

- [52 engine checks](../evidence/semantics/cross.tsv) require the actual backend, exit status, outcome and depth. SharedChoice exercises correlated map updates through the arena, packed, adaptive, threshold and portfolio modes. SignedSteps checks negative division and modulo with Z3 scalar, Z3 arena and cvc5. BranchStop checks exact deadlock at bounds zero, one and two. Encoding labels record requests, not a claim that every term uses an array.
- [64 fairness cases](../evidence/semantics/fairness.tsv) vary the initial node, the two independently enabled toggle edges, the two service guards and weak versus strong fairness. The third node is absorbing. Under weak fairness of Toggle a counterexample must eventually alternate or stay at a node with no toggle. Alternation avoids service fairly when at least one node disables it under WF, or both disable it under SF. This gives an independent decision procedure for the family. The harness also checks each Ridge lasso against the original bits, including the closing edge.
- Each of the 64 results agreed across forced scalar, forced arena, TLC and sTLA+. There were 32 violating and 32 satisfying cases per engine. Apalache 0.63.0 reported an unimplemented fairness operation on both representative probes. The two false validation flags on those rows indicate no comparable verdict.
- [The broader comparison](../evidence/semantics/engines.tsv) includes direct integer/Boolean relations. In RelationalSteps an advancing successor has x' greater than x and at most x+1, so it must equal x+1. The bound x' <= 2 permits two advances. The flag changes only on the second. Stuttering forever refutes unconditional progress, whereas weak fairness of Advance forces both advances. The explicit checkers cannot evaluate the unassigned primed read in this presentation. Apalache rejects the assignment order or unsupported expressions.

## Reproduction

Use a provisioned checkout and fresh directories. The scripts call Blood executables. The full reference campaign needs the external tools and source fixtures from [setup](../SETUP.md).

```bash
source env.sh
export RIDGE_BIN="$ROOT/runs/ridge"
d=$(mktemp -d "$ROOT/runs/validate.XXXXXXXX")
(cd parity && blood build --release --frozen -o "$d/parity")
"$d/parity" sorted
"$d/parity" engines "$ROOT" "$RIDGE_BIN" "$d/engines"
"$d/parity" cycles "$ROOT" "$RIDGE_BIN" "$d/cycles"
"$d/parity" differential "$ROOT" "$RIDGE_BIN" "$d/peers"
distribution/check.sh
```

CI runs local semantic checks, the sorted oracle, both Ridge cycle engines and the backend matrix. The full distribution check additionally runs the four-engine suite and numbered replay. Keep the two scopes separate when reporting results.
