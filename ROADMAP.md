# Ridge work queue

## Correctness audit follow-up

Ridge [shipped the fixes for R01–R13](README.md#releases-and-upgrades) from the [original audit](research/audit-9ef270f/README.md). All [36 audit cases](evidence/audit-followup/audit.tsv) pass. The [expanded regression suite](research/soundness/README.md) covers 46 CLI cases and Explorer.

- [x] **R01** Resolve local operators by declaration identity across source, IR, standard modules and exported predicates. Renaming a user definition must preserve the answer.
- [x] **R02** Apply TLC substitutions to the selected Init, Next and property exactly as through a forwarding definition. Test each entry point on both sides of the compiler.
- [x] **R03** Preserve all initial and boxed conjuncts in SPECIFICATION or reject unsupported forms explicitly. Require order independence.
- [x] **R04** Compare symbolic sequences extensionally, including primed operands. Check equality and its complement against the decoded ITF values.
- [x] **R05** Share state and action classification with Explorer. Check ENABLED, slot order and invariant identity over RPC.
- [x] **R06** Check all shorter prefixes before accepting a restricted search witness.
- [x] **R07** Check one enabled transition and its postcondition, including terminal destinations.
- [x] **R08** Record observed sample depths and distinguish finite exhaustion from solver failure.
- [x] **R09** Decode ITF values against module types and require nonvacuous replay.
- [x] **R10** Check unused local definitions in their lexical environment.
- [x] **R11** Share computed UNCHANGED lowering across frontends and publish structured results atomically.
- [x] **R12** Verify the web module inventory and display the search assumptions of each worker.
- [x] **R13** Gate completed checks on structured claims, depth and witness integrity.

The [independent suite](research/independence/README.md) covers the next five priorities on main. These checks cover the stated fragments.

- [x] **R14–R16** Check standard ITF loops, duplicate endpoints and Apalache monitor traces in one reader. Reject altered headers, indices, parameters and invalid closures.
- [x] **R17** Resolve acyclic constant dependencies across conjuncts and verify both orders in replay. Preserve simultaneous constraints and assumptions.
- [x] **R18** Choose guarded membership before building large products of statically bounded subsets. Exercise the same quorums with and without irrelevant state updates.
- [x] **R19–R20** Separate exact deadlock checks from property checks in `--independent`. Cover finite sequence membership, known infinite integer carriers and both tested successor orders.
- [x] **Regression gate** Pin 83 independent expectations, check 220 Ridge configurations and replay all 102 violations through TLC and sTLA+. Require rejection of malformed and unreachable witnesses.
- [x] **Function spaces** Keep the [11 reference disagreements](research/independence/code/regressions.blood) in CI. Check empty factors, symbolic aliases and guarded domains. Account for all 256 assignments on a two-element carrier in each encoding and distinguish concrete values under projected views.

See [the follow-up and reference comparisons](research/audit-followup.md). Keep the A01 self-loop and monitor pair as a control for reference disagreements. The [round-trip gate](parity/roundtrip.blood) now checks the [original 94 inputs](evidence/semantics/roundtrip.tsv) against both native and relational results. It also checks seven typed exports from Apalache and four negative controls. Expand the corpus as new structured relations become supported.

- [x] Upgrade the three native targets and the browser together. Pin the [sTLA+ release and its matching WASM deployment](distribution/stla.sh), and verify downloaded bytes before packaging.
- [x] Publish only the three Ridge executables. Check GitHub's per-asset digests against the build.
- [x] Keep quantifier bounds and trace decoding valid when a [generated sequence grows](corpus/RelationGrowth.tla).
- [x] Check [repeated bindings](corpus/SharedBindings.tla) as equality or membership on each path. Check both constraint orders, independent disjuncts, recursive call guards, stuttering and unsatisfiable initial predicates through source and typed JSON.

## Broader work queue

The [original parity plan](docs/parity-plan.md) describes the baseline, acceptance tests and how to adjudicate disagreements with Apalache. Use the checklist below for current status. Each completed item records a specific test. Broader gaps stay open.

Keep the checker and RPC code in Blood, the browser UI in strict TypeScript and existing upstream sources unchanged. Do not copy build outputs between machines.

1. **Soundness and differential testing**
   - [x] Recheck the packaged CLI against all 236 expected successes and check the original 24 replay results. Keep the 12 resolved [tutorial statuses](evidence/current/tutorial.tsv) separate from the eight historical reference timeouts.
   - [x] Reproduce Apalache #1798 with the three SMT options, a finite control and a negative control. Keep the exact answer separate from bug compatibility.
   - [x] Independently check all 357,760 sorted input classes per 8-bit tutorial variant in [Blood](parity/sorted.blood). Keep the original timeouts separate.
   - [x] Check 10,240 generated graphs against BFS and [compare 29 checks on four engines](research/semantics.md). Validate 43 of 48 primary CLI witnesses with both explicit tools, including all ten temporal loops.
   - [x] [Audit 112 numbered witnesses and 48 aliases](research/validation.md) with TLC and sTLA+, separating direct replay, positive choices and dialect interpretations.
   - [x] Reject flipped tutorial verdicts and validate the sorted oracle against versioned expectations.
   - [x] Check 52 engine combinations and 64 fairness cases against an independent finite oracle.
   - [x] Run [2,048 generated binary-word checks](research/sized.md), including two equivalent quantifier forms and independent replay of 1,024 mutants.
   - [x] [Check property scheduling against a TLA+ model](research/obligations.md) in both input orders, exercise 72 metamorphic checks and run 37 finite controls. Validate 67 projected histories for uniqueness within their commands.
   - [x] Check unused root declarations on source checks. Verify the bundled module manifest and run the original upstream CLI and Snowcat inputs against the package in CI.
   - [x] Check [42 recursive and nested witnesses](evidence/semantics/structured-replay.tsv) across three encodings. Verify the decision, first violating depth and decoded path using both explicit engines.
   - [ ] Expand mutation tests to all witness classes and diagnose solver interruptions across every consumer. Compare arbitrary projected values extensionally, including permuted set and function serializations.
   - [ ] Resolve every reference timeout independently. Validate successful traces, including values, bad-state indices and loop starts. Keep frozen status, live result and adjudicated semantics separate. Never count two timeouts as a pass.
2. **Symbolic arena and encodings**
   - [x] [Summarize unary affine predecessor recurrences](research/unbounded.md) and generate successors from sequence lengths, finite map domains and set carriers.
   - [x] Encode [symbolic integer sequence lengths](research/sized.md), propagate guarded set and function domains and sum unary polynomial increments through degree six.
   - [x] [Project concatenation and updates, generate sets from cardinality bounds and summarize independent polynomial accumulators](research/sized.md). Check finite restrictions with both explicit engines.
   - [x] Generate [nested finite collections](research/sized.md#nested-collections) inside functions, records, sequences and sets. Carry guards through function domains, reads, membership, updates, equality and ITF decoding. Check wide carriers and dependent inner domains with explicit controls.
   - [x] Canonicalize unordered ITF values before eliminating duplicate set members. Preserve sequence and tuple positions.
   - [ ] Extend the proof of index safety to expression guards and slices. Cover unbounded inner dimensions, symbolic bounds depending on other successors and arbitrary partial-domain constraints.
   - [x] Handle finite symbolic key aliases, record defaults independent of integer indices and guarded construction. Retain the zero-fallback probes in [the algorithm log](ALGORITHMS.md).
   - [x] Exercise symbolic indices, nested record and sequence values, aliasing updates to constant total maps and finite controls in the 34-case matrix. Use guarded alternatives for structured values.
   - [x] Add recursive guarded set membership, equality, intersection, flatten and duplicate-aware cardinality tests.
   - [x] Support lazy Int and Nat functions, captured state, symbolic writes, nested functions, records, scalar quantified equality and large squares. See the function tests.
   - [x] Compare curried maps extensionally, check nested function-space membership, symbolic guarded collections and nested trace replay in the 260 checks.
   - [x] Reuse first-active membership for symbolic ApaFoldSet and cardinality. Test aliases and filtered inputs in GuardedFold.
   - [x] Support finite recursive functions and operators in bounded checking, including FoldInt.
   - [x] Check symbolic membership, aliasing keys, mutually recursive operators and order-sensitive MapThenFoldSet with two explicit engines, three Ridge encodings and ITF replay.
   - [x] Project guarded recursive domains and reads without subset expansion. Check direct recursive reads over Nat and Int against TLC and sTLA+.
   - [x] Exercise symbolic Nat recursion with checked unfolding coverage, finite predecessor recursion through 100 and product-valued keys across three encodings.
   - [x] Support a fixed positive stride in [tail sums](corpus/StrideSums.tla). Check the final residue and reject a proof if the countdown can miss an equality base.
   - [x] Check [coupled affine updates](research/sized.md#coupled-updates), non-unit unary predecessors and invariant stride parameters. Reject unreachable equality bases and possible zero steps. Compare against synchronous iteration and finite TLA+ controls.
   - [ ] Extend recursion to changing strides, nonlinear accumulator products, more general mutual calls and termination arguments beyond recognized countdowns. Support arbitrary symbolic choosers without expanding all subsets.
   - [ ] Extend the array encodings beyond integers. Cover arbitrary function domains, nested records, sequences, variants, total maps, symbolic updates and all combinations in a cross-encoding matrix. Keep unsupported shapes explicit.
3. **Types and frontend**
   - [x] Enforce both nullary result annotation forms and round-trip captured local operators in JSON.
   - [x] Import simultaneous function and set-map binders and check both typed JSON exports of BoundIR. Compare [17 Boolean flag cases](evidence/semantics/boolean-options.tsv) against Apalache.
   - [x] Reproduce the [nine upstream cases](research/upstream/README.md), resolve exported operators across nested instances, parse nested record aliases, and check fast sync through depth four. Replay the initial five negative controls.
   - [x] Encode light-client and relay products symbolically. Preserve packet-delay Append correlations. Replay eight controls and the relay witness in both explicit engines, with pinned existential choices for light-client replay.
   - [x] Scope declaration annotations, normalize indexed type variables and compare a27 polymorphism with a positive and negative Snowcat control.
   - [x] Check the 71 Snowcat statuses and 14 standalone documentation statuses. Add linked residual row, higher-order function and structural occurs tests.
   - [x] Export inferred nullary signatures and root body types. Compare the SquareRecord signature and SquareType rejection span with Snowcat.
   - [x] Compare declaration signatures across 60 modules, typecheck unused definitions and preserve instantiated parameter constraints. Isolate the recursive fold discrepancy.
   - [x] Resolve the 47 one-sided exports. Preserve the two negative fold controls and document the remaining ReduceSet disagreement.
   - [ ] Compare inferred types and diagnostic spans, generalization, alias scope and higher-order operators against Snowcat. Complete annotation-aware formatting, highlighting and editor diagnostics.
4. **Temporal and exploration**
   - [x] Require a changing successor for finite choice assignments under structured fairness, including a stuttering option.
   - [x] Extend structured WF and SF to independent assignments and state guards, compare FairRecord with TLC and sTLA+ and retain the two-step lasso.
   - [x] Test weak versus strong fairness with an intermittently enabled action in direct formulas and TLC configurations.
   - [x] Check a temporal loop between two extensionally equal square functions with different bodies in SquareLoop.
   - [x] Compare projected subscripts, dependent primed assignments, existential actions and a lasso with a prefix against TLC and sTLA+. Check structured ENABLED and a deadlock at step 2.
   - [x] Require a visible change under fairness. Cross-check FairHidden via direct formulas, configuration files and both explicit tools.
   - [x] Quantify relational scalar ENABLED predicates, return loop indices from both Z3 and cvc5 and compare a nonempty prefix with explicit engines.
   - [x] Check mixed-frontier sinks with --exact-deadlock, relational structured successors, projected changes, leads-to, nested temporal IF and equivalence. Verify loop closure and force replay to traverse the loop.
   - [x] Check scalar relational Next predicates, enabledness and exact deadlock at the final depth. See [structured checking](research/structured.md) for the arena extension.
   - [ ] Extend fairness beyond the transition compiler's assignment fragment. Check arbitrary stuttering subscripts, lasso witnesses, deadlocks and temporal bounds. Verify simulation distributions and replay.
5. **Compatibility and tooling**
   - [x] Validate typed computed trace expressions and finite-support integer set VMT formulas.
   - [x] Exercise state-level ITF tracee, scalar VMT formulas, nested checker JSON, statistics-off config and Shai temporal checks.
   - [x] Check the scalar test command for a passing action, failed postcondition and deadlock. Cover space-separated CLI options and RPC dispatch in the launcher.
   - [x] Test offline restoration of a shared link, clipboard denial and manual selection on the browser build.
   - [x] Exercise all five Shai RPCs over HTTP/2 with the upstream schemas. Exercise the Explorer lifecycle including branching, disabled transitions, rollback, state assumptions, query, compact, nextModel and applyInOrder.
   - [ ] Compare full transcripts against upstream, including malformed requests, cancellation, concurrent sessions, exported operators, action labels, structured state assumptions and long-lived contexts.
   - [x] Replay a square closure with tracee and show it in the browser. Check ten additional WASM runs for five typed models.
   - [ ] Compare CLI defaults, config precedence, solver tuning, ApalacheIR and ITF, diagnostics and filesystem layout. Finish test, tracee, transpile and config commands.
   - [x] Check the 11 paired Quint/TLA+ lessons on both browser backends, generated TLA+ tabs, annotations, themes, cancellation, narrow viewports and compressed link round trip.
   - [ ] Add backward link compatibility tests, additional typed and temporal examples and automated screenshot comparisons. Keep Quint optional. Preserve Ridge naming throughout.
6. **Performance**
   - [x] Compare public TLA+ Examples on all four engines and eliminate incompatible read products in APDieHarder. See the study.
   - [x] Measure optimized four-engine wall time and peak RSS and separate empty-cache startup from reuse. See measurements.
   - [x] Resolve MC5_8 and MC9_8 PostconditionSorted. Require full encoding confirmation for speculative counterexamples. Compare nine reduced inputs on the two solver paths.
   - [x] Record optimized timings and validate all 80 processes for five four-engine comparisons.
   - [x] Reduce FiniteGraphs to 105 guards at depth 1 and packet delay to 1.86 s at depth 3. See [measurements](research/semantics.md). Keep all 27 states, both invariants and replay of both engines' constant-map witnesses.
   - [x] [Measure all nine protocol models and 80 timed processes](research/sized.md). Add native stage timings, clean-package sequence checks and checksums for three release assets.
   - [ ] Profile time by stage on larger models, including transition encoding, solving, and trace extraction. Rerun the four-engine suite on each release.
7. **Release**
   - [x] Package a single x86-64 ELF, verify frozen dependencies, test isolated launch and reject truncated payloads. Complete the source archive test with the existing host toolchain. Consolidate nine local Blood packages into workspace.blood.
   - [x] Test missing imports in a clean directory via the apalache symlink with an empty environment and bundled Apalache.tla.
   - [ ] Rebuild on a clean machine from locked sources, run unit, property, integration, end-to-end and browser tests in CI. Check the standard verify package and compiler tooling. Document all external runtime dependencies, remaining gaps, licenses and rollback procedure before declaring parity.
