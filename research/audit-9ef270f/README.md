# Ridge correctness and compatibility audit

> **Follow-up** — [R01–R05 were corrected on main](../soundness/README.md). The results below describe the audited versions. [R06–R13 corrections and evidence](../audit-followup.md) are also on main. A01 remains a reference discrepancy.

30 December 2026 · [Source under test](https://github.com/rnbguy/ridge/tree/9ef270fa388de8f37bb47c20a50d41370550e845) · [CI artifacts](https://github.com/rnbguy/ridge/actions/runs/52752662305) · [Reduced models](fixtures/) · [Raw comparisons](../../evidence/audit-9ef270f/comparisons.tsv) · [94-module sweep](../../evidence/audit-9ef270f/roundtrip.tsv)

**Five valid inputs produced false passes.** Two involve local names and three involve configuration overrides. All five reproduced on the published Linux x86-64 [v0.1.0-alpha.3](https://github.com/rnbguy/ridge/releases/tag/v0.1.0-alpha.3). The [36-case runner](reproduce.md) found ten mismatches on each binary, including four spurious violations and one late failure. Separately, an Explorer request can check the wrong invariant. Treat these as release blockers. This is a snapshot of open findings. No checker behavior or acceptance threshold changed in this audit.

## Scope and evidence

The revision contains 466 tracked files, including 106 Blood files (13,587 lines). The review covered the repository by subsystem. It combined a file inventory, targeted source inspection, CI artifact verification, new differential runs and negative controls. It does not certify every line or every accepted expression. The highest priority goes to a wrong definitive answer, then to misleading evidence or lost requests, then to compatibility and diagnostic gaps.

The main executable was the Linux x86-64 artifact from the linked run, SHA-256 `98f39831d8d87ba121038f060f894569f8ab2e921819e9d661f388d74a459196`. The separate release binary was checked against its published SHA256SUMS. Reference tools were [Apalache 0.63.0](https://github.com/apalache-mc/apalache/tree/67b8ec69d8b3d702ed9afcf6a4a086fe0ab3cb5f), TLC 1.8.0 and sTLA+ 1.13.0. Some existing replay tests use TLC from the Apalache JAR. New explicit comparisons used the standalone TLC JAR. No reference checker is assumed infallible.

## P0 findings

### R01 · Operator names can override the meaning of local definitions

[Names.tla](fixtures/Names.tla) imports no module. At x = 0, the local Nat is {1} and Cardinality(s) returns 3. Both x ∈ Nat and Cardinality({x}) = 1 are false. Ridge returns 0 through depth 2 for both. All three peers return 12 at Init. Renaming only the definitions and their uses to LocalSet and MyCount makes Ridge return 12 too. This affects both the scalar and arena routes. Typed JSON round trips preserve the error. The VMT export for SetOK even asserts x ≥ 0.

[Frontend lowering](../../checker/frontend.blood) recognizes names before verifying where the operator was defined. Resolve standard operators by declaration identity and origin, including higher-order references and aliases. Check [IR export](../../checker/jsonout.blood) and the [secondary compiler](../../checker/scalar.blood) against the same rule. Require alpha-renaming to preserve the verdict, failing frame and translated predicate.

### R02 · TLC overrides can disappear at the entry point

[Override.tla](fixtures/Override.tla) starts at 0, copies x and checks x = 0. All three reference tools and direct evaluation agree on the following violations. Ridge reports bounded success in every direct case.

| Config | Required behavior | Ridge |
|---|---|---|
| [InitSwap](fixtures/InitSwap.cfg) | Init is replaced by x = 1, so Good fails at 0 | 0 |
| [StepSwap](fixtures/StepSwap.cfg) | Next is replaced by x′ = 1, so Good fails at 1 | 0 |
| [InvSwap](fixtures/InvSwap.cfg) | Good is replaced by x = 1, false at 0 | 0 |
| [StepWrap](fixtures/StepWrap.cfg), [InvWrap](fixtures/InvWrap.cfg) | Same replacements through a forwarding definition | 12 at 1 and 0 respectively |

[Configuration](../../checker/config.blood) installs substitutions in the environment. [Task preparation](../../checker/driver.blood) lowers entry bodies directly, bypassing lookup on the entry itself. The error survives transpilation. In StepSwap, Z3 and cvc5 both found the emitted initial transition satisfiable and its conjunction with x′ = 1 unsatisfiable. Use a single resolution path for entry points and nested uses. Include constant initializers, views, replay and VMT in the regression matrix.

### R03 · SPECIFICATION silently loses conjuncts

[Config.tla](fixtures/Config.tla) defines SpecA and SpecB by swapping the order of Keep and Init. Both require x = 1 and preserve x. TLC and sTLA+ exhaust one state and pass both. Apalache rejects the noncanonical form. Ridge emits x = 0 at frame 0 for [A](fixtures/A.cfg), contradicting Keep, and passes [B](fixtures/B.cfg). Reordering the two boxed transition clauses in [C](fixtures/C.cfg) and [D](fixtures/D.cfg) also changes Ridge from 12 to 0. The emitted 1 → 0 edge violates the required Next conjunct, which allows only x′ = x. Both explicit tools reject multiple boxed transitions with 151 and Apalache rejects them with 255.

[Tree.configSpec](../../checker/config.blood) stores one initial and one transition name. Later clauses overwrite earlier ones. Preserve the full conjunction or reject unsupported decompositions before solving. Treat source order as a metamorphic test.

### R04 · Equality sees inaccessible sequence cells

In [GenSeq.tla](fixtures/GenSeq.tla), q and r have length zero and never change. The only possible pair is two empty sequences. Ridge returns 12 for both q′ = r′ and q′ ≠ r′. The equivalent negated disequality NotDiff also fails. The two ITF files are byte-identical. [The witness](../../evidence/audit-9ef270f/empty-equality.itf.json) refutes inequality and satisfies equality. The same spurious equality failure appears in the Pages WASM worker and the alpha.3 binary.

[Empty.tla](fixtures/Empty.tla) replaces the generators with concrete empty sequences. Ridge correctly returns 0 and 12 on that control. TLC and sTLA+ check the corresponding state equality on Empty. They do not model symbolic Gen. Apalache with the explicit action check described in A01 also returns 0 and 12 on GenSeq.

The [scalar array path](../../checker/direct.blood) tests a bare variable on the left when rejecting ordinary sequence equality. A primed operand gets through to SMT array equality. Only length and positions 1 through length are observable. Apply [extensional sequence equality](../../checker/sized.blood) uniformly or decline the fast path. Include zero length, positive length, unequal capacities, operand reversal and negation.

### R05 · Explorer indexes ENABLED as an action

[Enabled.tla](fixtures/Enabled.tla) has Avail == ENABLED Blocked, false at Init, an action Act and a true state predicate Safe. Loading invariants in that order advertised one state invariant and two action invariants. After committing Init, STATE index 0 returned SATISFIED and ACTION index 0 returned VIOLATED with a one-state trace. Both native checking modes correctly reject Avail at 0.

[Explorer](../../rpc/explorer.blood) propagates the prime inside ENABLED to its parent, unlike [checker classification](../../checker/checks.blood). The first state slot therefore checks Safe. Share level classification, preserve input-to-slot identity and exercise it at the RPC boundary. See [the recorded request sequence](reproduce.md#explorer).

## P1 findings

### R06 · Branch order changes the reported failure depth

[Product.tla](fixtures/Product.tla) has two actions. Slow adds one to x and Fast assigns 2. At bound 2, the default search reports x = 0, 1, 2 for Next. Swapping the disjuncts with Flip yields x = 0, 2. Explicitly selecting the arena also returns the shorter trace in both orders. The three peers find the one-step failure. The longer path is valid. Its depth is unsafe to use for choosing the earliest failing obligation.

[The automatic search](../../checker/portable.blood) returns the first successful [action pair](../../checker/products.blood). Check all shorter prefixes before accepting a candidate as earliest. Test both branch orders at bounds 1 and 2, also with competing obligations.

### R07 · A one-step test checks beyond the postcondition

[Terminal.tla](fixtures/Terminal.tla) has exactly one edge, 0 → 1. The postcondition After holds there. Apalache `test Terminal.tla Init Next After` exits 0. Ridge exits 12 and emits a deadlock at 1. [One-step setup](../../checker/post.blood) requests exact deadlock checking and [search](../../checker/portable.blood) checks the destination. Require an initial action and check its postcondition. Include disabled actions and false postconditions as negative controls.

### R08 · Simulation overstates how far it ran

On Terminal with deadlocks disabled, length 3, invariant C and three runs, Ridge reports three paths through depth 3 with `reached=3`. No path extends past depth 1. With trace output enabled and two runs it exits 1 with `Empty frontier at 2`. Ordinary Z3 checking reports bounded success with `reached=1`. A separate cvc5 check at bound 2 is inconclusive with `cvc5 frontier: unsat`.

[Simulation](../../checker/driver.blood) publishes the requested length. Aggregate actual sample depths and termination reasons. Exercise both trace modes and distinguish finite exhaustion from solver failure in [cvc5](../../checker/cvc.blood).

### R09 · ITF replay can change a record into a function

[Label.tla](fixtures/Label.tla) violates Inv at frame 0. [Its ITF](../../evidence/audit-9ef270f/tag-record.itf.json) contains an ordinary record with fields tag and value. [Replay](../../checker/replay.blood) treats tag as a variant discriminator and writes `("key" :> (0))`. TLC and sTLA+ both exit 0 with **zero initial states** on the generated replay. This does not validate the witness. The existing [witness check](../../parity/witness.blood) correctly requires a violation.

A separate input check is missing in [tracee](../../checker/tracee.blood). On Enabled, x is declared Int. Reading a trace with x = TRUE and evaluating x succeeds and echoes TRUE. Decode against declared types, including record fields and variant payloads. Validate each state before evaluation and require replay to reach the bad frame.

### R10 · An unused local can escape typechecking

[Shadow.tla](fixtures/Shadow.tla) defines an unused root with `LET Ill == 1 + TRUE IN x`. Checking Ok succeeds natively and in the browser. Apalache rejects the local definition with 120. The explicit checkers never evaluate it. This is a static coverage gap. Check local declarations in their lexical environment before [lowering](../../checker/frontend.blood) discards unreachable bodies. Include an unused well-typed sibling and a reachable bad local.

### R11 · Source and typed JSON disagree and output directories can mix results

[EnabledView.tla](../../corpus/EnabledView.tla) passes Inv at depth 2. Its typed JSON export succeeds but checking that export exits 1 with `unknown constant v__1` and no requested result file. Advance uses UNCHANGED on a **computed** parity expression. Inspect how [IR import](../../checker/jsonin.blood) and [relation lowering](../../checker/relations.blood) recover that operand. The precise source of the empty identifier remains open.

Two additional CLI hazards surfaced. An unknown option exits 1 without a structured result. More seriously, running Safe then Avail on Enabled with the same output directory exits 1 on the second run with `Result already exists`, leaving a **bounded Safe result beside new Avail violation files**. [Result publication](../../checker/verdict.blood) detects the collision too late. Preflight output paths before emitting artifacts and publish each run atomically. Consumers should check the exit code, property and run identity.

## P2 findings and coverage limits

### R12 · The browser packages a smaller module set and uses different semantics

[Sixteen requests](../../evidence/audit-9ef270f/browser.tsv) ran in Chromium against the published Pages artifact from the audited build. Both backends failed to resolve Option for [PackageOption](../../corpus/PackageOption.tla), which the native package accepts. Option is absent from the [worker module list](../../web/bridge.ts) and the site assets. Compare the module manifests in CI and publish the supported subset.

The Ridge worker reproduced R04, R06 and R10. On Terminal, Ridge reported deadlock while sTLA+ passed with deadlock checking disabled. For [Obligations.Returns](../../corpus/Obligations.tla), Ridge found no violating lasso at bound 2 and sTLA+ reported a temporal violation with stuttering. These are different search and behavior assumptions. Show them explicitly before comparing answers. Both backends passed [the Quint counter](../../quint/examples/counter.qnt) and reported a two-state violation for [the negative control](fixtures/discard.qnt). This small pair only exercises the translation path.

### R13 · The status gate misses a changed successful depth

In a disposable copy of the CI evidence, changing only `Depth 10` to `Depth 0` in CLI row 633 (Bug20201118, length 10) still gave `cli true` and exit 0 in [the gate](../../parity/gate.blood). This demonstrates an undetected mutation. The original row reported depth 10. Require structured evidence of the reached bound or a justified early stop, as well as status. Mutate the property, failure index, loop start and trace values independently.

The [tutorial baseline](../../evidence/current/tutorial.tsv) has 12 resolved reference statuses and eight historical timeouts (11, 12, 13, 15, 17–20). The former roadmap count of 18 and two did not describe this file. The independent [sorted enumeration](../../parity/sorted.blood) covers versions 5, 7 and 9. It finds invalid reads for version 7 and none for versions 5 or 9. Keep independent classifications separate from the original timeout column.

Native Apple execution is outside the Linux push job. Cross-compilation cannot establish runtime parity. In particular [RPC](../../rpc/api.blood) uses a Linux UUID source and the [runner](../../rpc/runner.blood) invokes timeout. The documented RPC scope is Linux. No macOS runtime failure is inferred here.

## A01 · Apalache 0.63.0 misses an action violation on a self-loop

[Idle.tla](fixtures/Idle.tla) starts at x = 0. Its only reachable edge is 0 → 0. Both Different (x′ ≠ x) and One (x′ = 1) are false on that edge. Encoding the step as UNCHANGED x, x′ = x or x′ = 0 gives six direct checks. **Ridge returns 12 at step 1 on all six. Apalache returns 0 on all six.** Both tools reject the state invariant Bad at frame 0. Default deadlock handling, retaining disabled transitions and checking invariants after transitions did not change the Different result.

[IdleMonitor.tla](fixtures/IdleMonitor.tla) saves the preceding x in prev and sets taken on the first step. Moved checks `~taken \/ prev # x`. AtOne checks `~taken \/ x = 1`. All four tools reject both on the first edge. They accept AtZero. This gives TLC and sTLA+ equivalent state predicates to check without using action formulas as state invariants.

A focused Apalache run with `--tuning-options=search.invariantFilter=1->.*` rejects Different. For GenSeq it accepts PrimeEq and rejects Diff, where both unfiltered checks exit 0. This option selects only step 1. It is a diagnostic control, unsafe as a general checking policy.

The likely explanation is visible in the pinned [action filter](https://github.com/apalache-mc/apalache/blob/67b8ec69d8b3d702ed9afcf6a4a086fe0ab3cb5f/tla-bmcmt/src/main/scala/at/forsyte/apalache/tla/bmcmt/SeqModelChecker.scala#L190-L205). The [change test](https://github.com/apalache-mc/apalache/blob/67b8ec69d8b3d702ed9afcf6a4a086fe0ab3cb5f/tla-bmcmt/src/main/scala/at/forsyte/apalache/tla/bmcmt/trex/TransitionExecutorImpl.scala#L176-L210) can skip an assertion when no referenced variable changed. An action has no preceding truth value at Init. The [filtered executor](https://github.com/apalache-mc/apalache/blob/67b8ec69d8b3d702ed9afcf6a4a086fe0ab3cb5f/tla-bmcmt/src/main/scala/at/forsyte/apalache/tla/bmcmt/trex/FilteredTransitionExecutor.scala#L73-L90) rechecks assertions excluded at the previous step. The observation is specific to this build. Preserve the semantic answer in Ridge.

## What the broader tests established

| Source | Exercise | Observation |
|---|---|---|
| New [Blood checks](../../parity/findings.blood) | [36 expectations](expected.tsv), two Linux binaries | [Identical results](../../evidence/audit-9ef270f/findings.tsv). 26 matched. Five false passes (R01–02), four spurious violations (A, C, GEqual, GNotDiff) and one late witness (Product). The CLI checks on Avail pass. R05 requires RPC. |
| New [cross-checks](../../evidence/audit-9ef270f/comparisons.tsv) | 19 configurations on four engines and 11 direct checks on two | Raw exit codes, including rejections. Compare the predicates and traces above before classifying a discrepancy. Several checks are controls for the same defect. |
| New [sweep](../../evidence/audit-9ef270f/roundtrip.tsv) | 94 inputs with Init, Next and Inv | Native completed 76 (74 bounded, two violations). Both array settings completed 76 each, forced arena 75, relational 85, cvc5 nine. 92 typed exports succeeded, 40 rechecks completed. **No conflicting verdict or reached depth where both sides completed.** |
| Rerun | 10,240 graph cases against BFS, 52 engine checks, 260 matrix rows | All validated. The graph IDs were unique. The tests do not cover arbitrary relations. |
| Rerun | 2,048 word checks and 64 small fairness models | All word checks including 1,024 mutant cases validated. Scalar, arena, TLC and sTLA+ passed 256/256 fairness comparisons. The two separate Apalache attempts returned 255. |
| Rerun | [87-property matrix](../../evidence/semantics/polynomial.tsv) | Byte-identical to the saved table. Ridge matched all 87 expectations. TLC and sTLA+ each matched 46 with 41 unresolved. Apalache matched 29 with 56 unresolved and two other outcomes, IndexLogic/Inv and BranchStop/Inv. BranchStop expects a reachable sink, a stricter deadlock query. |
| Rerun | Nine [original protocol inputs](../upstream/README.md) | Ridge returned eight bounded passes and the relay witness at their specified bounds. No fresh cross-engine timing comparison. |
| Rerun | 60 paired typed exports | 649/650 declaration signatures agree after normalization. [FiniteSetsExtTyped/ReduceSet](../../evidence/guarded/signatures.tsv) differs in variable sharing for the fold result and accumulator. |
| Audited CI evidence | Upstream CLI, Snowcat and documentation | 331/344 CLI statuses match including 236/236 expected successes. Eleven recursion examples and TestFolds are accepted extensions. [InfDomFun](../../ALGORITHMS.md) remains a semantic difference. 71/71 Snowcat and 14/14 documentation statuses match, including 13 documentation rejections. |
| Audited CI evidence | 72 metamorphic cases, 432 property schedules, [112 numbered traces](../validation.md) | 224 replay outcomes across two tools. 71 original traces, 39 with positive choices, one initial-frame interpretation and one empty-function interpretation. These classes are distinct. |

The sweep used length 2, deadlock checking off, no per-model setup and an eight-second per-process limit. Some inputs are deliberately invalid or require options. Native had 11 invalid inputs, two type errors, one unsupported input and four inconclusive results. Of 85 relational completions, 75 also completed natively. FiniteGraphs timed out in the relational sweep and subsequently passed in 11.7 seconds. The table retains the timeout. A frontend bug shared across engines can agree everywhere.

## Next verification order

1. Block publication of misleading answers for R01–R05. Check both direct and transformed models, including RPC and exported predicates. A clean rejection limits damage but leaves parity work open.
2. Require the shortest failure for R06 and verify every reported frame for R07–R09. Confirm that replay reaches the violating state.
3. Close R10–R13 with negative tests for lexical typing, IR round trips, output collisions, package drift and evidence mutations. Retain the A01 monitor as a reference control.

[Run the probes](reproduce.md) · [Roadmap](../../ROADMAP.md)
