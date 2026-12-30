# Corrections to the five P0 audit findings

The [December audit](../audit-9ef270f/README.md) records the behavior of older binaries. The [expanded regression suite](expected.tsv) exercises the affected rules and nearby controls. It has 46 CLI cases at bound 2. A separate [native Explorer test](../../rpc/tests.blood) exercises the real checker through JSON-RPC requests.

| Evidence | Outcome |
|---|---|
| [Before](../../evidence/soundness/before.tsv), Linux x86-64 [22771c7](https://github.com/rnbguy/ridge/actions/runs/52760070946) | 11 of 46 matched. The mismatches include 18 false passes, ten false alarms and seven rejected or unsupported cases. Several cases test the same defect. |
| [After](../../evidence/soundness/after.tsv) | All 46 match the expected property, verdict, exit status, bound and reached frame. Violation traces have contiguous indices and the expected length. |
| [Original audit rerun](../../evidence/soundness/audit.tsv) | 35 of 36 match, up from 26. The one remaining mismatch is R06. Product still reports a valid two-step trace when a one-step counterexample exists. |
| [Reference runs](../../evidence/soundness/references.tsv) | 39 source cases compared with Apalache 0.63.0, TLC 1.8.0 and sTLA+ 1.13.0 where supported. The other seven cases check Ridge's typed JSON round trip. |
| [Witness replay](../../evidence/soundness/replay.tsv) | 23 applicable counterexamples, including the five from typed JSON, reproduced the expected Witness failure with both explicit tools. |

## Semantic rules

- **R01** — The [frontend](../../checker/frontend.blood) follows SANY declaration identities through aliases before recognizing a standard operator. The scalar compiler and typed export use the same test. [Local](fixtures/Local.tla) defines Nat, Int, Cardinality and a local Len. [Standard](fixtures/Standard.tla) uses their library meanings. Passing a named operator to Apply and reloading the typed JSON must preserve both meanings.
- **R02** — [Configuration](../../checker/config.blood) resolves nullary overrides by declaration before lowering the task. This covers entry points, nested calls, constant initializers, replay and projections. Cycles, duplicate replacements and higher arities fail explicitly. [Binding](fixtures/Binding.tla) checks direct versus forwarded definitions. [Params](fixtures/Params.tla) tests a replacement using a configured constant in both declaration orders. In the exported VMT, Z3 and cvc5 accepted the initial transition to 1 and rejected copying the initial 0.
- **R03** — Preserve all initial conjuncts and each action's stuttering subscript. A single safety relation retains Ridge's convention of checking real steps for deadlocks. Multiple boxed actions constrain one successor simultaneously. In [PairSpec](fixtures/PairSpec.tla), `[X]_x /\ [Y]_y` permits either coordinate to change or both to stay put. Reaching (1,1) from (0,0) takes two steps. The explicit disjunction Next, Spec and Swap must all find that depth. Unsupported decompositions are rejected. Replay requires named clauses for compound configurations.
- **R04** — Both direct and relational [sequence encodings](../../checker/sized.blood) compare lengths and elements at indices 1 through length. [Sized](fixtures/Sized.tla) varies capacities, length, contents, priming, operand order, conditionals and negation. An empty sequence has no observable array entries beyond its length.
- **R05** — The checker publishes its [property level](../../checker/obligations.blood) in the IR. [Explorer](../../rpc/explorer.blood) uses it to preserve the input order within each level. The test checks three state slots and two action slots, including an ENABLED formula and its negation.

## Reading the comparisons

The reference table records exit codes. A 0 means success, 12 means a violation and 151 or 255 indicates rejection here. `na` means no comparable command was run. The separate replay table records 0 for successful replay generation and 12 for each independent Witness failure. A successful exploration of zero states would fail that validation.

Apalache rejects the seven noncanonical SPECIFICATION cases. TLC and sTLA+ reject the four multiple-box configurations. The directly expanded PairSpec transition provides a finite control on all three tools. For ConstInit the explicit tools use `K = 1` and Next set to Jump, equivalent to applying the selected constant initializer. Ridge-only flags are omitted from peer commands.

Symbolic Gen inputs have no direct explicit-state equivalent. For action predicates, the `step_one` column reruns Apalache with `--tuning-options=search.invariantFilter=1->.*`. All 13 such trials agree with the first-step semantics. Three unfiltered runs miss violations on self-loops, consistent with [audit A01](../audit-9ef270f/README.md). The filter isolates one step and cannot establish a full bounded result.

## Running the checks

After [setup](../../SETUP.md), use a fresh directory and an absolute package path.

```bash
source ./env.sh
work=$(mktemp -d)
export RIDGE_BIN="$ROOT/runs/ridge"
(cd parity && blood build --frozen --release -o "$work/parity")
"$work/parity" findings "$ROOT/research/soundness" "$RIDGE_BIN" "$work/cases"
blood test ridge_rpc --engine native --frozen
```

The Linux [acceptance job](../../distribution/acceptance.sh) runs the CLI suite against the package and uploads `accept-soundness.tsv`. The RPC test runs in the native test step. The reference and expanded witness tables document separate audit runs. The [original reproducer](../audit-9ef270f/reproduce.md) remains available to track the outstanding P1 finding.
