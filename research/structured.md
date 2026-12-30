# Structured checking and interchange

See the [new four-engine results](../evidence/semantics/structured.tsv). An unresolved result indicates that the engine produced no comparable answer.

Run the Blood parity binary with `semantic "$ROOT" "$RIDGE_BIN" "$fresh_directory"` for the local gate or use differential for the four-engine matrix. Each directory must be new. The CLI contracts also exercise successful and rejected typechecks, JSON round trips, postconditions, settings, trace expressions and VMT.

## Successors

Use --relational for predicates whose primed reads precede assignments. The scalar backend handles integers and Booleans. The arena discovers necessary generators in conjunctions in dependency order. Each remaining predicate restricts the same chosen successor. Positive conjunctions distribute over action disjunctions and finite existential generators, with at most 4,096 alternatives per expansion. Each conjunct retains the scope of its witness. Disjuncts have separate alternatives and share the final state selectors. A private quantified successor handles enabledness. Open products have independent Int and Bool leaves. Collections need complete generators. Unsupported shapes must remain inconclusive.

RelationProduct first reads the new function, set and sequence. Its only nonstuttering target has q = <<1>>, s = {1} and f[0] = 1. OrderedProduct expresses the same relation in assignment order. All four tools agree on that control. Only Ridge completes the unordered pair. RelationOpen permits every strictly increasing integer with a true flag, plus stuttering. A first step to 101 refutes the proposed upper bound of 100.

RelationFresh invokes the same existential operator twice. Different choices are legal even though both occurrences use the same source binder. The failing property requires equality. OrderedFresh removes the redundant primed read and all four engines find unequal successors. RelationBranches also checks a nested disjunction, finite existential and open integer driving a sequence generator under both Next and ENABLED.

## Type constraints

A recursive fold over a set of A with initial accumulator B must accept a reducer (A, B) => B and return B. The empty branch fixes the type of the accumulator. The recursive result supplies the second argument of the reducer. The two branches must agree. FoldTypes instantiates this twice with different types. In typing/FoldWrong the Boolean base conflicts with the integer demanded by addition. Apalache 0.63.0 accepts this mutation and exports a signature with independent base and reducer result types. Ridge rejects it. Keep the ReduceSet discrepancy visible in the signature matrix.

KeepGood and KeepBad check the argument that disappears when a polymorphic imported operator is inlined. The declaration location includes the module name. Ridge now rejects KeepBad as Snowcat does.

## Recursion and quantified functions

Native checking retries an unresolved recursion obligation from a clean context with budgets 24, 48 and 96. A reachable cutoff stays inconclusive. The web and probe paths retain the initial budget. DeepSymbol exercises both recursive functions and operators to 35. TLC and sTLA+ confirm both answers on the finite domain. Wide leaves the input unbounded. [Arithmetic summaries](unbounded.md) now cover the affine predecessor fragment.

IndexLogic defines f[i] = i+1 on Int. The strict inequality follows from adding one and j = i-1 proves the nested existential. The negative control fails at i = -1. Apalache 0.63.0 reports a violation even for Inv and exports an empty map at state zero. That map cannot satisfy Init. This identifies a disagreement and a non-replayable witness. It does not isolate a cause in the encoder or decoder. Neither explicit engine enumerates Int.

## Interchange and CLI

ScopedIR and OrderedProduct were exported by both Ridge and Apalache. Checking each JSON file with Ridge reproduced the source verdicts for Inv and Bad. First-order calls evaluate arguments in the caller and resolve the body against module globals and fresh parameters. The importer accepts single bounded binders. Sequence-valued states use ITF arrays, including nested record fields. VMT flattens closed products into typed scalar leaves. A one-step check of ScopedIR with a false next ready bit is unsatisfiable in Z3.

## Remaining work

- Extend successor planning to arbitrary polarity, dependent infinite binders and collection constraints without an explicit candidate domain.
- Compare expression-level types, higher-order parameters, imported aliases and rejection locations across all Snowcat cases.
- Add induction or a termination argument for unbounded recurrences. Extend quantified function reasoning beyond solver-supported fragments.
- Cover recursive JSON calls, recursive LET, multi-binders, complete source positions and portable representations for infinite traces.
- Extend VMT beyond finite integer sets and products, broader settings and diagnostics, and compare complete CLI and RPC transcripts.
