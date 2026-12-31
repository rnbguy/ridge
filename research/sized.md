# Symbolic sizes and recursive sums

## What the solver sees

Run the following checks with the packaged Ridge binary.

    ridge check --relational --no-deadlock --length=4 --inv=Inv corpus/RelationLength.tla
    ridge check --relational --no-deadlock --length=4 --inv=Bad corpus/RelationLength.tla
    ridge check --relational --no-deadlock --length=4 --inv=Inv corpus/RelationCarrier.tla
    ridge check --no-deadlock --length=4 --inv=Inv corpus/PolySum.tla

The [integer sequence encoding](../checker/sized.blood) uses one array per variable per frame. Cell zero is a nonnegative integer length. Positive cells up to that length are observable. Equality checks the length and exactly that prefix. An array with a different unused tail represents the same sequence. Private successors under ENABLED and the deadlock test have the same length constraints as ordinary transitions.

Only reads with a checked index scope enter this encoding. The bound index can range over DOMAIN q or 1..Len(q). A conjunct equating Len(q) with the upper limit also suffices. Facts never cross a disjunction from one arm to another. Other reads fall back to the arena or fail explicitly. The direct path covers integer sequences alongside integer and Boolean state in relational safety checks. It does not cover nested sequences, arbitrary slicing, temporal loops or every quantified formula. Z3 can return unknown.

[RelationConcat](../corpus/RelationConcat.tla) exercises append, concatenation, conditional sequences and single-index updates. A derived sequence supplies a length and a formula for the element at any in-domain index. Concatenation adds the lengths. An index beyond the left operand reads the right operand at the original index minus the left length. Equality quantifies over the observable prefix. Append and concatenation with a singleton give equivalent length proofs. Proofs about different input variables stay separate.

[RelationGrowth](../corpus/RelationGrowth.tla) reproduces a missed violation in the published Linux x86-64 alpha.4 executable. The generated initial sequence has at most one element. Next assigns a two-element sequence. Quantifying only over the initial capacity missed index 2 and incorrectly reported a pass. Now only a fixed input can reuse that capacity. The relational decoder reads the length of each state independently. The Blood gate checks the complete second state for both source and typed JSON.

    ridge check --relational --no-deadlock --length=2 --inv=Inv corpus/RelationGrowth.tla

The solver can pick a very large length even for a short counterexample. Ridge reads lengths first and then queries the same model for elements. When a length exceeds 4096 it asks for another satisfying model with smaller lengths. A failed retry cannot certify the property. The Large contract requires an inconclusive result and no truncated trace.

For sets and maps, [shape planning](../checker/shapes.blood) retains each candidate's membership guard. A subset may include a candidate only if it was present. A function over that subset receives a fresh result for each distinct present key. Equivalent keys are coalesced via the same equality test as ordinary function constructors. The carrier is limited to 4,096 candidates. Guarded maps represent key presence directly. For a set without an explicit carrier, [RelationCardinality](../corpus/RelationCardinality.tla) supplies a necessary finite size bound. The planner uses an existing carrier first, then the tightest literal cap available. For an upper bound of n, choose up to n fresh elements and guard each independently. For exact size n, keep all n elements. Every set within the bound can be represented by assigning its elements to slots. The original constraint still checks extensional cardinality, so duplicate elements cannot fake a larger set. A lower bound alone cannot justify this construction. Fresh elements may be integers, Booleans, products or recursively bounded collections. Pairwise comparison limits this path to 128 slots. Larger caps and unbounded sizes without another generator remain inconclusive. The [ordered control](../corpus/OrderedCardinality.tla) enumerates a powerset for independent checking.

## Nested collections

The [planner](../checker/nested.blood) starts with necessary facts from one positive action arm. Under a universal quantifier over a set it can apply the body to each member. For a sequence or function, quantification over its full domain provides facts about each indexed value. Projections through record fields and tuple positions preserve the subject. An outer concrete index can determine a child's domain. In [RelationRows](../corpus/RelationRows.tla) row i has keys 1 through i.

For each child use an exact length, an exact finite function domain, a finite set carrier or a cardinality cap. The original predicates still check all generated values. Scope and subject must both match. An implication, disjunction, lower bound or quantifier over only part of the domain cannot supply an unconditional cap. [RelationScope](../corpus/RelationScope.tla) checks these four refusals, both from source and after JSON export. A missing complete generator leaves the result inconclusive. The allocation limits are 32 levels and 4,096 slots per successor tree, with a tighter limit of 128 for pairwise cardinality checks.

For a [guarded map](../checker/domain.blood), key i contributes a pair when it is present and no earlier present key is equal to it. This rule chooses exactly one representative of each equivalence class even when different symbolic keys coincide. A read requires a present matching key. A write outside the domain leaves the map unchanged. Compare functions by inclusion of their guarded pairs in both directions. Decode only active pairs, and sort serialized sets, maps and record fields before eliminating duplicate elements in an enclosing set. Sequence and tuple positions stay ordered.

[RelationWide](../corpus/RelationWide.tla) has 14 possible keys. Splitting on each candidate used to generate up to 16,384 domains before the size constraint could run. The new representation uses 14 candidate pairs. [OrderedWide](../corpus/OrderedWide.tla) independently generates the 15 legal domains. [RelationBuckets](../corpus/RelationBuckets.tla) covers a set of records containing sequences of sets.

## Why the recursive shortcut is exact

For a fixed base c at m, consider first the unit step F(n-1) + P(n). The [recognizer](../checker/summation.blood) checks the identity of the callee, the countdown argument, a common positive stride and coefficient one for the recursive result. It computes a polynomial of degree at most six by checked convolution. A multiplier that depends on n cannot scale a recursive call.

Let k = n-m. Write D_j for the j-th forward difference of P at m+1. For k nonnegative the answer is

    c + sum over j from 0 to degree(P) of D_j * choose(k, j+1).

It gives c at k=0. Subtracting the value at k-1 uses Pascal's identity and yields the Newton expansion of P(n). This proves the recurrence independently of the unrolling budget. The main SMT query clears denominators with (degree+1)! and keeps a unique integer solution. Under quantifiers the expression stays inline. Host overflow fails explicitly. The equality base case keeps a lower-bound obligation. Unsupported recurrences retain guarded evaluation, including the possibility of an inconclusive result.

PolySum exercises a sum of squares and a signed cubic increment above a nonzero cutoff. The false bound already fails at x=120. Both explicit engines confirm this on the finite control. Unit tests compare 2,541 evaluations with direct iteration, in addition to the affine tests. [TailSums](../corpus/TailSums.tla) also covers a countdown in any parameter position and simultaneous updates of several integer accumulators. For each accumulator a the recursive call must pass a + P(n), with coefficient one on a and no dependency on another accumulator. A call decreasing n by one adds exactly the same finite differences to each initial accumulator as the corresponding unary sum. The original base expression is evaluated once with those final values. An equality guard retains the obligation that the countdown reaches its stopping value. A change of callee prevents the shortcut. When a delta depends on another accumulator, Ridge tries the matrix test below.

[StrideSums](../corpus/StrideSums.tla) exercises a fixed positive step s in a tail call. Starting from n with a cutoff m, the number of calls is k = max(0, ceil((n-m)/s)). The final index is n-ks. For a threshold test the base expression sees this actual index, which can fall below m. For an equality test Ridge must prove that the index equals m. The negative control `Exact(3*x+1, 7)` never reaches zero, so a proof of its claimed value would be unsound.

The symbolic encoding takes the forward differences of the polynomial in i given by P(n-is) at i=0. Substituting these into the same Newton sum computes all k increments with a number of terms determined by the polynomial degree. The concrete path traverses the same samples in reverse, starting one step above the final index. The Blood unit tests compare 540 such sums and their final indices with direct iteration. [UnaryStride](../corpus/UnaryStride.tla) checks the same descent for unary operators and recursive functions. For a function on Nat the final argument must also be nonnegative. Monotone descent then keeps every intermediate read in Nat. [ParamSteps](../corpus/ParamSteps.tla) passes the stride unchanged as an argument. Ridge requires positivity only on paths that enter the step, and checks divisibility for equality bases.

## Coupled updates

The [matrix recognizer](../checker/coupled.blood) accepts simultaneous affine combinations of integer arguments plus a polynomial in the countdown n. Add a constant coordinate and the required powers n² through n⁶ to form a column vector v. The argument n already supplies the linear coordinate. Each row of M computes one next value from the same old vector. Expand the power rows using the substitution n ↦ n − s. A symbolic stride parameter is itself a coordinate and is supported for coupled updates through degree one.

Try periods p from 1 through 8. With D = Mᵖ − I, require Dʰ = 0 for some h no larger than the matrix width. The width is limited to 16 to keep the factorials representable. For k = pq + r steps, where 0 ≤ r < p, the binomial theorem gives

    M^k v = (I + D)^q M^r v = sum over j from 0 to h−1 of choose(q,j) D^j M^r v.

The vanishing matrix identity holds for every initial vector. It justifies the finite expansion even when the solver chooses an unbounded input. A failed identity test falls back to the existing recursion engine. Overflow in host arithmetic cannot justify a result. General nonlinear recurrences, a stride that changes during descent, arbitrary mutual recursion and induction remain open.

[CoupledSteps](../corpus/CoupledSteps.tla) exercises polynomial growth, a two-way dependence, a periodic swap and a two-step descent. [OrderedCoupled](../corpus/OrderedCoupled.tla) exposes the power recurrence as ordinary simultaneous transitions. A separate Blood test compares 508 signed and residue-sensitive cases to direct iteration, and checks rejection of a nonlinear product and a Fibonacci transfer.

## Oracle and interoperability

The [Blood word generator](../parity/words.blood) independently enumerates every binary word of lengths one through four for a family of 512 coefficient and length choices. It computes a tight bound on a weighted observation of each bit, its position and its cyclic successor. Each instance has four runs. One pair uses symbolic sequences and universal quantifiers. The other enumerates words and excludes an existential violation. Both forms have a strict mutant. Every mutant must produce a one-state ITF witness with the right length, binary entries and exact maximum. There were 2,048 successful runs including 1,024 verified mutants. CI samples eight seeds. To repeat the full campaign use a fresh output directory.

    runs/parity words "$PWD/runs/ridge" "$PWD/runs/word-campaign" 512

The [comparison](../evidence/semantics/polynomial.tsv) distinguishes unsupported inputs from disagreements. OrderedLength is a finite restriction of the unbounded relation. OrderedCarrier enumerates the same successor graphs as RelationCarrier. BoundIR exercises multi-variable comprehensions and function constructors. Ridge checked both the Ridge and Apalache 0.63.0 typed JSON exports of BoundIR, passing Inv through depth two and finding Bad at depth one. The importer resolves all domains in the enclosing scope and binds fresh names for the body. General tuple patterns, fully typed expression exports and diagnostic parity remain open.

Native profiling with --profiling=true appends elapsed nanoseconds for frontend, lowering, type inference and search to profile.tsv. For JSON input the import is entirely in frontend. Search includes encoding, solver work and any model decoding. The counters exclude launcher extraction and final artifact writes. See [installation and verification](../README.md#releases-and-upgrades) and [rollback](../distribution/README.md#native-builds) for packaged builds.

## Command-line spellings

The [Boolean option matrix](../evidence/semantics/boolean-options.tsv) compares exit codes on NatCounter with check, --length=1 and --inv=Inv, adding one argument per row. The original implementation rejected nine of the first eleven arguments that Apalache accepted. Ridge now accepts explicit true, false, yes, no, 1 and 0 for debug, no-deadlock, output-traces, profiling, smtprof and write-intermediate. An explicit false overrides a true checker setting. The packaged CLI also recognizes a separate Boolean token, without consuming the next module path for a standalone switch.

These checks compare acceptance. Ridge emits profile.tsv and its own diagnostic wording. The Apalache run directory, profile-rules.txt and profile.csv formats remain distinct. The clean-install regression also checks relative JSON export without a PWD variable. Resolve the actual working directory before starting the parser in the bundled module directory.

## 30 December 2026 measurements

On the [87-case suite](../evidence/semantics/polynomial.tsv), Ridge matched 87 expected results. Apalache matched 29, disagreed on 2 and left 56 unresolved. TLC and sTLA+ each matched 46 and left 41 unresolved. This selection stresses relational, recursive and temporal cases. Many are outside the executable fragment of the reference tools. IndexLogic and BranchStop retain their previously identified disagreements. The latter uses a stronger mixed-frontier deadlock contract in Ridge.

The [80 timed invocations](../evidence/semantics/optimized.tsv) include one warm-up per tool and case. All passed the result and depth checks. The table shows wall time in milliseconds, using the median of the three remaining fresh processes per cell. Tool order rotates between rounds. The run used two Linux vCPUs, a Blood release core with optimization level 3 and full LTO, the pinned Apalache distribution, its bundled TLC and the pinned sTLA+ CLI. Some local test work overlapped the first rounds. Startup contributes substantially. The bounded and exhaustive searches use different algorithms and stopping rules.

| Case and bound | Ridge | Apalache | TLC | sTLA+ |
|---|---:|---:|---:|---:|
| NatCounter, 4 | 28 | 2368 | 929 | 18 |
| HourClockTyped, 15 | 55 | 1615 | 570 | 16 |
| RecordExcept987, 6 | 39 | 2128 | 585 | 17 |
| TwoPhase TMCommittedEx, 7 | 336 | 3220 | 745 | 24 |
| TwoPhase RMAllCommittedEx, 10 | 3651 | 5074 | 707 | 26 |

The [nine pinned original protocol checks](../evidence/semantics/industrial.tsv) used the same optimized core. Eight passed through the requested bounds. Relay produced its expected depth-two witness. These are individual runs. The [stage counters](../evidence/semantics/stages.tsv) locate two different costs. Single-chain checking spent 7.19 of 7.30 seconds in search, with a peak of about 530 MiB. IBC core spent 1.14 of 1.58 seconds in the frontend. The next profiling step is to separate solver time from formula construction inside search and measure parsing on repeated identical module graphs.

These measurements cover the checker at f79d5f2 before the follow-up CLI spelling and working-directory fix. The packaged binary has additional first-run extraction cost. Reproduction requires the pinned external tools and protocol sources described in the [upstream study](upstream/README.md).

    runs/parity differential "$PWD" "$PWD/runs/ridge" "$PWD/runs/comparison"
    runs/parity bench "$PWD" "$PWD/runs/ridge" "$PWD/runs/trials"
    runs/parity upstream "$PWD" "$PWD/runs/ridge" "$PWD/runs/study" "$PWD/runs/real" ridge
