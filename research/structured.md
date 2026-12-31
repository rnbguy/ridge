# Structured checking and interchange

The [current four-engine matrix](../evidence/semantics/collections.tsv) has 169 checks per tool. The [earlier run](../evidence/semantics/structured.tsv) used a smaller corpus. A match means agreement with the stated expectation for that case. An unresolved run produced no comparable answer. This suite deliberately includes relational constraints and infinite domains outside some engines' input languages. Counts describe the suite and do not estimate general tool accuracy.

| Engine | Matched | Disagreed | Unresolved |
|---|---:|---:|---:|
| Ridge | 169 | 0 | 0 |
| Apalache 0.63.0 | 56 | 2 | 111 |
| TLC 1.8.0 | 88 | 0 | 81 |
| sTLA+ 1.37.0 | 88 | 0 | 81 |

[SharedBindings](../corpus/SharedBindings.tla) constrains x twice in both Init and Next. Each conjunction selects a value once. A second constraint compares values, even if they occupy different cells. Only a selected recursive argument needs to be in its domain. The [finite control](../corpus/SharedFinite.tla) restricts the choices to 0..2. The two equations force the same initial value 1 and successor 2 in either model. All four tools produce that trace for Bad on the finite control. Apalache rejects the recursive operator in the unbounded model, and the explicit checkers cannot enumerate Nat.

The [Blood regression](../parity/roundtrip.blood) checks eight Init and Next combinations against four invariants, both from source and after typed JSON export. It checks the first violating depth and the values in the trace, and distinguishes an empty initial set from a violation even though both exit with code 12.

The two disagreements are IndexLogic (see below) and BranchStop. The latter asks for a deadlocked state even when another branch can continue. Ridge uses its exact deadlock option. Apalache reports no error at that bound. The matrix preserves the distinction between these checks.

The matrix uses TLC 1.8.0 at revision 209da27 with an 8 MiB Java thread stack. Its default stack sometimes overflowed on the finite 120-step recursion control. Both explicit engines confirm the invariant and find the depth-zero violation for the [fixed-stride tail calls](../corpus/StrideSums.tla) over their finite input set.

The new cases include sequence growth beyond a generator bound, concatenation and updates, simultaneous recursive accumulators, and set successors with only a size bound. Both explicit engines confirm the finite controls. For example, OrderedCardinality enumerates the powerset of 0..3, while RelationCardinality bounds the number of elements and constrains each one. The former confirms the invariant, a pair with distinct elements, an empty successor and a successor containing 3. Apalache finds those three counterexamples and rejects the invariant with ENABLED. The [encoding notes](sized.md) describe the proof obligations and limits.

Run the Blood parity binary with `semantic "$ROOT" "$RIDGE_BIN" "$fresh_directory"` for the local gate or use differential for the four-engine matrix. Each directory must be new. The CLI contracts also exercise successful and rejected typechecks, JSON round trips, postconditions, settings, trace expressions and VMT.

## Coupled and nested controls

The 54 additions contribute 54 expected decisions for Ridge, 16 comparable answers from Apalache and 28 from each explicit engine. Every comparable answer agrees. Count the remaining results as unresolved. In particular, Apalache rejects the enabledness checks on the ordered collection models. It also requires a constant range for the state predicate on OrderedRows.

[CoupledSteps](../corpus/CoupledSteps.tla), [UnaryStride](../corpus/UnaryStride.tla) and [ParamSteps](../corpus/ParamSteps.tla) each have an unbounded initial predicate and a finite restriction. TLC and sTLA+ check the recursive equations directly on the finite inputs. Apalache rejects the recursive operators. [OrderedCoupled](../corpus/OrderedCoupled.tla) instead exposes the update for squares and cubes as a transition. It starts with two signed offsets and checks an invariant plus a failing bound at depth two. All three reference tools can check that formulation.

Each nested relation has an explicit generator for comparison. The first property in each pair checks the shape and enabledness. Safe isolates the state predicate so tools that reject ENABLED can still check it. Bad and Other test different successor choices.

| Relational specification | Explicit control | Property of the successor |
|---|---|---|
| [RelationNested](../corpus/RelationNested.tla) | [OrderedNested](../corpus/OrderedNested.tla) | Two distinct singleton sets, including an impossible enabledness query |
| [RelationLayers](../corpus/RelationLayers.tla) | [OrderedLayers](../corpus/OrderedLayers.tla) | Function returning sequences of optional singleton sets |
| [RelationRows](../corpus/RelationRows.tla) | [OrderedRows](../corpus/OrderedRows.tla) | Sequence of maps with domains determined by each row index |
| [RelationWide](../corpus/RelationWide.tla) | [OrderedWide](../corpus/OrderedWide.tla) | Empty or singleton function domain chosen from 14 keys |
| [RelationBuckets](../corpus/RelationBuckets.tla) | [OrderedBuckets](../corpus/OrderedBuckets.tla) | A set of records containing sequences of sets |

The [Blood replay gate](../parity/structured.blood) runs 23 checks per SMT encoding, including 14 deliberately false properties. Across three encodings that yields 42 traces and 84 independent replay checks. It checks the structured verdict and exact depth, counts ITF states and generates a replay module from each witness. TLC and sTLA+ must each reach the final failing predicate on the supplied path. Relational runs also check exact deadlock. See the [replay results](../evidence/semantics/structured-replay.tsv). Reproduce with `runs/parity structured-replay "$ROOT" "$ROOT/runs/ridge" "$fresh_directory"` after installing the oracles.

## Successors

Use --relational for predicates whose primed reads precede assignments. The scalar backend handles integers and Booleans. The arena discovers necessary generators in conjunctions in dependency order. Each remaining predicate restricts the same chosen successor. Positive conjunctions distribute over action disjunctions and finite existential generators, with at most 4,096 alternatives per expansion. Each conjunct retains the scope of its witness. Disjuncts have separate alternatives and share the final state selectors. A private quantified successor handles enabledness. Open products have independent Int and Bool leaves. [Nested planning](sized.md#nested-collections) propagates necessary bounds through full-domain quantifiers, fields and tuple positions. Collections need complete generators. Unsupported shapes must remain inconclusive.

RelationProduct first reads the new function, set and sequence. Its only nonstuttering target has q = <<1>>, s = {1} and f[0] = 1. OrderedProduct expresses the same relation in assignment order. All four tools agree on that control. Only Ridge completes the unordered pair. RelationOpen permits every strictly increasing integer with a true flag, plus stuttering. A first step to 101 refutes the proposed upper bound of 100.

RelationFresh invokes the same existential operator twice. Different choices are legal even though both occurrences use the same source binder. The failing property requires equality. OrderedFresh removes the redundant primed read and all four engines find unequal successors. RelationBranches also checks a nested disjunction, finite existential and open integer driving a sequence generator under both Next and ENABLED.

## Type constraints

A recursive fold over a set of A with initial accumulator B must accept a reducer (A, B) => B and return B. The empty branch fixes the type of the accumulator. The recursive result supplies the second argument of the reducer. The two branches must agree. FoldTypes instantiates this twice with different types. In typing/FoldWrong the Boolean base conflicts with the integer demanded by addition. Apalache 0.63.0 accepts this mutation and exports a signature with independent base and reducer result types. Ridge rejects it. Keep the ReduceSet discrepancy visible in the signature matrix.

KeepGood and KeepBad check the argument that disappears when a polymorphic imported operator is inlined. The declaration location includes the module name. Ridge now rejects KeepBad as Snowcat does.

## Recursion and quantified functions

Native checking retries an unresolved recursion obligation from a clean context with budgets 24, 48 and 96. A reachable cutoff stays inconclusive. The web and probe paths retain the initial budget. DeepSymbol exercises both recursive functions and operators to 35. TLC and sTLA+ confirm both answers on the finite domain. Wide leaves the input unbounded. [Arithmetic summaries](sized.md#coupled-updates) also cover polynomial sums, fixed and parameterized strides and selected coupled affine transfers.

IndexLogic defines f[i] = i+1 on Int. The strict inequality follows from adding one and j = i-1 proves the nested existential. The negative control fails at i = -1. Apalache 0.63.0 reports a violation even for Inv and exports an empty map at state zero. That map cannot satisfy Init. This identifies a disagreement and a non-replayable witness. It does not isolate a cause in the encoder or decoder. Neither explicit engine enumerates Int.

## Interchange and CLI

ScopedIR and OrderedProduct were exported by both Ridge and Apalache. Checking each JSON file with Ridge reproduced the source verdicts for Inv and Bad. First-order calls evaluate arguments in the caller and resolve the body against module globals and fresh parameters. The importer accepts single bounded binders and simultaneous function and set-map binders. It shares nested EXCEPT lowering with the source frontend. Recursive operators, recursive functions, folds, ordinary imported definitions, variant intrinsics and large decimal literals are covered by the [round-trip tests](../parity/roundtrip.blood). The [94-model rerun](../evidence/semantics/roundtrip.tsv) preserves all 76 definitive default results and all 86 definitive relational results through typed JSON. The earlier [sweep](../evidence/audit-9ef270f/roundtrip.tsv) lost 35 of the 76. The earlier relational timeout on FiniteGraphs now completes and matches the default decision. Both deliberately ill-typed inputs still fail export. The 92 successful exports include inconclusive and unsupported checks. The [independent import gate](../evidence/semantics/apalache-ir.tsv) loads seven actual Apalache exports and checks four known failures at their expected depths.

Sequence-valued states use ITF arrays, including nested record fields. VMT flattens closed products into typed scalar leaves. A one-step check of ScopedIR with a false next ready bit is unsatisfiable in Z3.

## Remaining work

- Extend successor planning to arbitrary polarity, dependent infinite binders and collection constraints without an explicit candidate domain.
- Compare expression-level types, higher-order parameters, imported aliases and rejection locations across all Snowcat cases.
- Add induction or a termination argument for unbounded recurrences. Extend quantified function reasoning beyond solver-supported fragments.
- Extend recursive LET and tuple-pattern coverage in JSON. Preserve complete source positions and provide portable representations for infinite traces.
- Extend VMT beyond finite integer sets and products, broader settings and diagnostics, and compare complete CLI and RPC transcripts.
