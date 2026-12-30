# Ridge after the first parity pass

This plan records the baseline before the [validation work](../research/validation.md) and [released audit fixes](../README.md#releases-and-upgrades). See the [roadmap](../ROADMAP.md) for current priorities and [coverage](../COVERAGE.md) for supported features.

Proposed execution plan · 30 December 2026 · [Ridge 4152456](https://github.com/rnbguy/ridge/tree/4152456) · [Apalache 0.63.0 at 67b8ec6](https://github.com/apalache-mc/apalache/tree/67b8ec69d8b3d702ed9afcf6a4a086fe0ab3cb5f)

## Decision

Aim for a drop-in interface on a named, versioned subset of Apalache. Give every Ridge answer an explicit scope. Preserve independently supported improvements even if the reference disagrees. Keep the existing default behavior during migration and make stronger checks explicit. An unsupported request or incomplete search must never be reported as a successful check.

This is a repository-wide architecture and evidence review. It inventories all 384 tracked paths at the baseline, samples implementation paths and compares the pinned reference and run artifacts. It is not a line-by-line proof or a fresh run of every suite. The [roadmap](../ROADMAP.md) tracks completed tests, [coverage](../COVERAGE.md) records limits, and this document orders the next work. Keep implementations, oracles and generators in Blood. Use TypeScript for the web client and existing scripts for orchestration.

## What changes the priorities

1. **The gate accepts contradictory answers.** In a temporary copy of the saved 20-case report I changed column 3 from 0 to 12 for cases 11 and 20 and replaced the diagnostic with a synthetic one. With all other reports unchanged, `parity gate` printed `tut true` and exited 0. [The timeout branch](../parity/gate.blood) accepts either result when the baseline has 124. [The independent search](../parity/sorted.blood) covers 357,760 ordered classes per version. Connect that evidence to the exact property and bound. This experiment establishes a test defect, not a wrong solver verdict.
2. **There are 64 additional witnesses to audit.** The stored CLI run has 160 violation files across 48 commands. Of these, 112 are numbered and 48 are aliases. Comparing file contents within each command gives 112 distinct payloads. Cases 2365, 2376 and 2744 have 37, 20 and 10 numbered traces. The unnumbered file matches the last in each. [The writer](../checker/driver.blood) emits all of them. [The audit](../parity/audit.blood) follows one logged path per command. Both explicit engines validated 43 of those 48, including ten temporal cases. A separate command, 1839, has empty Init. Preserve that distinction.
3. **A passing status can conceal a weaker question.** Rechecking BranchStop with Inv at length four gave 0 by default, 12 at depth one with exact deadlock checking, and 0 with deadlocks disabled. The live branch can continue while another reachable state has no successor. [Apalache's frontier check](https://github.com/apalache-mc/apalache/blob/67b8ec69d8b3d702ed9afcf6a4a086fe0ab3cb5f/tla-bmcmt/src/main/scala/at/forsyte/apalache/tla/bmcmt/SeqModelChecker.scala#L130-L151) and per-state enabledness answer different questions. Document the scope before classifying a discrepancy as a bug.
4. **Exit-code parity understates and overstates progress.** 331/344 frozen CLI statuses agree. Eleven recursion inputs and TestFolds are accepted extensions. InfDomFun is a semantic disagreement with [point-update and neighbor controls](../ALGORITHMS.md). All 71 Snowcat statuses agree, yet [649/650 signature comparisons](../evidence/guarded/signatures.tsv) agree. ReduceSet differs in argument and accumulator sharing. Test both a valid polymorphic fold and ill-typed mutations before choosing the correct signature.
5. **CI at the planning baseline.** [The baseline run](https://github.com/rnbguy/ridge/actions/runs/52617851311) passed build, Linux ARM64, macOS ARM64 and Pages. The tagged release job was skipped. CI includes a Ridge-only semantic run and 128 generated graphs. The 10,240-graph BFS campaign and [29 four-engine cases](../evidence/semantics/engines.tsv) are separate evidence. Ridge met all 29 expectations, each explicit tool met 20 with nine unresolved, and Apalache met eight with 20 unresolved and one frontier difference. These deliberately difficult checks cannot estimate general success rates.

## How to decide a disagreement

Track two independent results per case. The **interface result** compares accepted syntax, defaults, command status, output files, diagnostics and protocol behavior against the pinned version. The **semantic result** compares Init, constants, Next, deadlock mode, property kind, depth convention, fairness and any restrictions before comparing verdicts.

| Observation | Evidence required | Policy |
|---|---|---|
| Both find a violation | Replay each trace against its source and property. Require a shortest witness only where promised. | Accept different valid witnesses. |
| One passes and another reports a violation | Minimize and replay the violation. For a finite domain enumerate the reachable graph at the same bound. | A valid in-scope counterexample refutes the pass. Block a Ridge false pass. |
| One rejects or times out | Check whether the language fragment is supported. Use an independent oracle or a proved reduction. | Preserve the raw rejection or timeout. Record an extension only with evidence. |
| Both pass | Use exact small-domain enumeration, negative controls and metamorphic variants. | Label bounded, exhaustive or inductive according to actual coverage. |
| Infinite or partially defined expressions | State the preconditions. Distinguish invalid inputs, underspecification and total-function semantics. | Never substitute an arbitrary finite cutoff or default. Keep unknowns open. |
| Likely upstream defect | Pin inputs, versions, solver flags, logs, smallest failing model, opposite control and semantic argument. | Preserve a regression and prepare an upstream reproducer. Require review before changing an expected result. |

TLC and sTLA+ share ancestry. Z3 and cvc5 can consume the same faulty formula. Count independent constructions, not votes. Keep the historical Apalache pin for regressions and maintain a separate comparison against a newer verified release when available. Never refresh the historical baseline in place.

## Execution order

### P0.1 · Repair the evidence gate first

- Introduce a versioned expectation manifest in parity with case ID, input digest, command, bound, property, raw reference observations, adjudicated expectation, justification and evidence link. Move filename-specific exceptions from gate.blood into data. No model-name branches in checker code.
- Record structured verdicts alongside legacy text. Distinguish bounded pass, complete finite exploration, inductive result, path found, simulation sample, invariant failure, deadlock, empty Init, unsupported, ill-typed, unknown, timeout, resource exhaustion and crash. Record requested and reached bounds separately.
- Start with tutorial 11 and 20. Require bounded success through ten for the two sorted postconditions on their recorded inputs. Keep the historical timeouts. Check that the independent algorithm models the same inputs and arithmetic. Add the overflow variant as a failing control.
- Require distinct case IDs, complete rows and valid artifact paths. Reject malformed, missing, stale and duplicate evidence, truncated outputs, wrong depths and mutated verdicts. Retain the raw result if an oracle cannot decide.

**Exit test.** The saved run passes. Flipping either adjudicated tutorial verdict fails. A timeout cannot turn green by matching a timeout. Changing a case name alone cannot change checker behavior.

### P0.2 · Make every counterexample accountable

- Enumerate numbered files, verify the alias and announced count, and compare each trace to its own depth. Derive and check the failing index, constants, types, view, history, actions, loop entry and fairness. For nondeterminism, compare validity and promised uniqueness under the view.
- For HandshakeWithTypes 1072/1112 and View 2365, pin concrete existential choices for positive edges where justified. Proving deadlock needs absence of **any** successor. Use a separate exact constraint or a justified finite reduction for that obligation.
- For Slicer5 2275, adjudicate primed Init under the actual input-language contract. For Bug3158 3079, specify typed Gen membership and its relation to the empty function. Preserve the source. Report a dialect limitation when there is no equivalent TLC model.
- Mutate middle edges, final property, parameters, loop index, closing action and fairness independently. Reject invalid witnesses and distinguish rejection from validator failure. Audit Apalache-generated traces too.

**Exit test.** Account for 112 numbered traces in this snapshot, with 48 alias checks and no silent omissions. Future runs derive the count from the manifest and output. Every unresolved entry has a reason and a next experiment. Release claims exclude unresolved cases.

### P0.3 · Unify semantic obligations across execution paths

- Separate option resolution, typed task construction, strategy selection, solving and rendering in driver.blood and portable.blood incrementally. First add characterization tests. Share the result contract with the native CLI, WASM and RPC. Keep existing human-readable output stable.
- Differentially force scalar, arena, packed, adaptive and threshold representations on their overlapping fragments. Exercise flags and portfolio cancellation. Require witnesses from speculative paths to survive full checking. A partial search may not establish absence.
- Compare exact deadlock at depth zero, at the final bound and one step beyond. Exercise mixed frontiers, disabled branches, stuttering, arbitrary projections, dependent primed reads and existential choices. Compare weak and strong fairness on exhaustive small graphs, including cycles with nonempty prefixes.
- Audit concrete i64 arithmetic versus SMT integers, partial function reads, division, modulo, negative operands and overflow. Test guarded undefined expressions, cache reuse, recursion cutoffs and solver unknowns under negation. Prefer exact arithmetic or an explicit inconclusive result.

**Exit test.** No unexplained semantic mismatch on supported intersections. Every unsupported combination fails explicitly. Force timeout, cancellation, budget and overflow paths and verify the same classification across consumers.

## Subsystem backlog after the P0 checks

Each row names working behavior, remaining work and a concrete exit test. P1 work can proceed once the corresponding P0 contract is stable. P2 work depends on a validated baseline.

| Priority and code | Working today | Next deliverable and acceptance test |
|---|---|---|
| P1 · [Frontend](../checker/frontend.blood), tree, imports, annotations, rewrite, order and [modules](../modules) | SANY XML, UID resolution, selected INSTANCE substitution, operator inlining and typed helper modules | Build a matrix for nested INSTANCE, WITH, LOCAL, EXTENDS conflicts, LET shadowing and higher-order arguments. Alpha-renaming and equivalent expansion must preserve types and behavior. Preserve source spans. |
| P1 · [Types](../checker/infer.blood), types, tooling and [signatures](../parity/signatures.blood) | Structural inference, aliases, rows, variants, unused definitions and exported declarations | Adjudicate ReduceSet first. Compare inferred expression types, fresh instantiation, rejected spans and diagnostic categories against Snowcat. Round-trip formatted annotations through parse and typecheck. |
| P1 · [Arena](../checker/lift.blood), arrays, products, membership, functions, mapfold, lambda, quantified and recursion | Guarded alternatives, symbolic products, finite recursion, lazy Int/Nat maps and selected product keys | Separate value identity, guard construction and SMT rendering. Exercise aliasing writes, nested variants, records, sequences, higher-order maps and chooser domains under all three encodings. Validate against an independent finite evaluator. Keep reachable recursion cutoffs inconclusive. |
| P1 · [Transition and temporal logic](../checker/relations.blood), enabled, fair, direct, scalar and config | Structured enabledness, selected WF/SF, leads-to, nested Boolean formulas and lasso replay | Define shared semantics for Next and ENABLED. Add arbitrary subscript tests, multiple fairness clauses, action properties and temporal bounds. Compare direct formulas with SPECIFICATION configurations and independently enumerate small fair cycles. |
| P1 · [Solver and optimization](../checker/portable.blood), cvc, compact, symbolic, packed, plan, parallel, prune and induction | Incremental Z3, scalar cvc5, portfolio, parallel samples and targeted preservation proofs | Isolate solver transport and parse errors. Compare both solvers on supported fragments. Validate optimization preconditions by deleting a guard or changing a branch. Check simulation seed reproducibility and reachable outcomes before reporting distributions. |
| P1 · [CLI](../checker/driver.blood), commands, settings, config, post and [launcher](../distribution/cli.blood) | Basic commands, selected flags, scalar test and VMT, state-level tracee | Inventory the upstream command classes in mod-tool. Compare aliases, option spelling, precedence, cwd, run directories, error codes, stdout/stderr and files. Complete test, tracee, transpile and config. Run the same golden transcripts against the packaged binary and apalache alias. |
| P1 · [IR](../checker/jsonin.blood), jsonout, replay, tracee, view and path | Partial ApalacheIR and ITF, multiple errors, private function tags | Test bidirectional import, export and recheck with Apalache. Compare normalized types, declarations and locations. Keep private tags explicit. Fail portable export when no faithful representation exists. |
| P1 · [RPC](../rpc) | Five Shai operations and replay-based Explorer sessions | Compare real Shai and JSON-RPC transcripts with pinned schemas. Test branching, structured assumptions, rollback after failed batches, errors, parallel clients, cancellation and expiration. No stale state or leaked jobs. |
| P1 · [Toolchain and delivery](../distribution), [CI](../.github/workflows/ci.yml), workspace and package lock | Three native targets, frozen packages, smoke tests and Pages | Add scheduled full differential and replay runs. Verify available Blood verification tooling on small pure routines such as selector consistency and loop bounds. Test clean extraction, interrupted installs, offline use, dependency licenses, signed release provenance and rollback. |
| P2 · [Quint](../quint) and [browser](../web) | Blood IR decoder and translation, local WASM, Carbon editor, compressed sharing and paired lessons | Extend module graphs, typed operators and temporal translation. Compare source semantics with emitted TLA+ and native Ridge. Test old links, cancellation, offline upgrades, large traces and accessibility. Resolve the earlier Primer preference separately before any redesign. |
| P2 · [Research](../research), [corpus](../corpus), [examples](../examples) and [evidence](../evidence) | Protocol controls, multicore and representation experiments | Publish one scaled TwoPhase, Paxos, Raft and IBC matrix. Separate original models from adapters. Report timeouts, p50/p95, RSS, SMT size, startup and solve times. Preserve the 27-state graph and both witnesses. Track the 105-guard FiniteGraphs result and the 1.86-second packet-delay observation as baselines, with repeated runs before performance claims. |
| Continuous · [Documentation](../docs), [ADRs](adr), setup, contributing, notices and security | Architecture choices and experimental coverage already recorded | Generate coverage from test evidence with input revisions and expiry. Reconcile stale counts and unsupported-feature statements. Document native/browser/RPC differences and update the compatibility table with every new claim. |

## Development sequence and release rules

1. **First change** — add failing regression tests for the tutorial mutation and classify the two timeouts. Close P0.1 before widening the acceptance set.
2. **Second change** — add a witness inventory and a replay report per numbered file. Preserve unconfirmed reasons. Then tackle the three unresolved model families involving infinite bounds, primed Init and Gen separately.
3. **Third change** — introduce the typed result at the solver boundary, followed by CLI, RPC and WASM adapters. Freeze old text and exit codes in fixtures. Migrate one consumer at a time.
4. **Fourth change** — run cross-representation, arithmetic, ENABLED and temporal campaigns. Add shrinking and retain minimized regressions. Use the results to prioritize semantic fixes over broad refactoring.
5. **Compatibility milestone** — publish a versioned manifest of supported commands, expressions, encodings, artifact formats and RPC methods. Record exact matches, intentional extensions, known upstream discrepancies and unresolved items separately.
6. **Beyond parity** — expand symbolic domains, verified optimizations, Quint and larger protocols only with a positive control, a failing control and a declared completeness boundary.

**Per change** run frozen checks, lint, Blood unit tests, targeted transcript and semantic tests, the graph smoke subset and relevant browser or RPC tests. **Scheduled** run all frozen suites, the full generated graph set, the four-engine matrix, numbered replay and cross-encoding campaigns. **Before release** exercise packaged binaries on clean hosts, stress workers and sessions, reproduce discrepancies and publish the exact compatibility scope.

Block a release of an affected feature for a confirmed false pass, an invalid witness, an incomplete result labeled complete, a missing required case or an unexplained regression in the supported contract. A documented unsupported case remains visible without forcing Ridge to copy a reference error.
