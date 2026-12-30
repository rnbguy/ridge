# Corrections for R06–R13

The [December audit](audit-9ef270f/README.md) records the original failures. On the [preceding build](https://github.com/rnbguy/ridge/commit/958dd14d6b36360923bf502bd60b8df2d3f4d780), the original runner still reported one late failure. All [36 audit cases](../evidence/audit-followup/audit.tsv) now match. The [consumer checks](../parity/consumers.blood) exercise additional CLI contracts and [both replay engines](../evidence/audit-followup/consumers.tsv).

## Search and reporting

- **R06** — A restricted action pair or preliminary probe gives an upper bound on the first failure. [Search](../checker/portable.blood) checks every shorter prefix of the original transition relation before accepting the candidate. On Product, projecting away the independent function leaves initial value 0 with successors 1 and 2. Both orders fail `Inv` at depth 1. A competing invariant excludes 1. Both failures occur at depth 1, so request order decides the tie. Exercise both orders at bounds 1 and 2.
- **R07** — `test` requires an enabled action at the source and checks its postcondition at the destination. A terminal destination is legal. The ordinary `--exact-deadlock` command still checks the final state.
- **R08** — [Simulation](../checker/driver.blood) reports the minimum and maximum observed depths and counts runs that exhausted their frontier. Preserve the last feasible trace when the next frontier is empty. With deadlock checks off, the Z3 and [cvc5](../checker/cvc.blood) safety checks distinguish an unsatisfiable extension from an unknown solver result. The latter remains inconclusive.

## Trace and frontend integrity

- **R09** — [ITF input](../checker/itftypes.blood) uses the source module's inferred types, including nested fields and variant payloads. An ordinary `{tag: Str, value: Int}` stays a record. The original [Label witness](../evidence/audit-9ef270f/tag-record.itf.json) must cause an invariant failure on both TLC and sTLA+. A replay that explores zero initial states fails this test. `tracee` checks each input state before evaluating expressions.
- **R10** — [Declaration checking](../checker/frontend.blood) retains nullary and parameterized local definitions inside their lexical scope. Variant tag access constrains a generic parameter to an open variant row. This also keeps the upstream Option tests typable.
- **R11** — Source and [typed IR](../checker/jsonin.blood) share the same lowering of `UNCHANGED` over expressions and tuples. A computed parity is a constraint between two frames. Only actual variables may be assignment targets. [Structured runs](../checker/verdict.blood) stage files in a private sibling directory and rename it as a unit. Preflight rejects occupied destinations. A malformed option still records `invalid-input` when the command requests a result at an available destination.

## Distribution and validation

- **R12** — The [web build](../web/build.mts) checks the native module inventory and hashes, then supplies the same inventory to the offline worker. Ridge receives all 12 packaged modules. The explicit worker uses its standard Sequences and Bags and the community Folds. [Offline tests](../web/pages.test.mts) exercise package resolution, shortest failure, static rejection and two deliberate differences in search policy.
- **R13** — [Scope checks](../parity/scopes.blood) compare structured results with the live text output and [versioned expectations](../evidence/scopes-v1.tsv). These pins record 224 decisive upstream CLI runs and 19 decisive tutorial runs from the preceding build. They preserve the selected property, all obligations, bound, reached depth, deadlock mode and verdict, without pinning a particular solver model. CLI rows 1086 and 1099 stop at depth 4 of 5 and require explicit frontier exhaustion. The remaining rows retain their status checks. The eight historical tutorial timeouts still need the separate [adjudication policy](../evidence/expectations-v1.tsv).

The validation TSV preserves the original first four columns. Completed checks and simulations add the depth or simulation log, JSON summary, ITF witness (or `-`) and a SHA-256 checksum of that witness field. The checksum detects accidental edits. [Numbered replay](../parity/audit.blood) also compares the alias with the actual run file, checks frame and loop information, and exercises the [documented replay interpretations](validation.md). In isolated copies of the live report, changing only the logged depth, selected property, frame index, loop start, state value or frontier marker made the gate fail.

## Reference comparisons

[Exit codes and controls](../evidence/audit-followup/references.tsv) were collected on Linux with Apalache 0.63.0, TLC 1.8.0 and sTLA+ 1.13.0. The explicit controls for `test` use a one-edge graph. `C` holds initially and at the destination, while `Init` holds only at the source. For the disabled action both explicit engines report deadlock (11), and Ridge and Apalache report a failed test (12). The simulation control uses length 3, three runs and both trace modes. Apalache explicitly reports short executions.

On `EnabledView` both explicit checkers agree with Ridge. Apalache reports unsupported syntax. On `Obligations.Returns`, `Next` toggles between 0 and 1, so every closed `Next` loop visits 0. Stuttering forever at 1 violates the recurrence. Bounded and explicit results here have different behavior assumptions. The browser displays those assumptions. These checks cover the reported findings and leave the broader [parity plan](../docs/parity-plan.md) in place.

## Reproduction

On a provisioned Linux checkout with the native binary and parity driver built, run the following from the repository root.

```sh
source env.sh
work=$(mktemp -d)
runs/parity consumers "$ROOT" "$ROOT/runs/ridge" "$work/consumers"
runs/parity findings "$ROOT/research/audit-9ef270f" "$ROOT/runs/ridge" "$work/audit"
distribution/acceptance.sh "$ROOT/runs/parity" "$ROOT/runs/ridge" "$work/accept"
```
