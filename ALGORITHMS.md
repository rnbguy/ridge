# Algorithm and compatibility log

Each entry records the condition for using the technique, the observable result and a case that could refute it. These are engineering comparisons with Apalache 0.63.0 (67b8ec6). No claim of research novelty follows from the differences.

## 1. Infinite integer domains and finite overrides

In [DefaultProbe](corpus/DefaultProbe.tla) the state variable is a total function on Int. At initialization its value is the constant function 7 updated at 3 to return 1. Every step leaves it unchanged. The TLA+ update law yields

```tla
f[i] = IF i = 3 THEN 1 ELSE 7
```

This law and induction on UNCHANGED settle this example for all times. Ridge's automated runs separately check finite bounds.

| Predicate | Semantic result | Ridge, all modes | Apalache oopsla19 | Apalache arrays and funArrays |
|---|---|---|---|---|
| f[3] = 1 | Holds | Pass | Violation | Violation |
| f[2] = 7 | Holds | Pass | Violation | Violation |
| f[3] = 0 | False initially | Violation | Pass | Violation |
| f[2] = 0 | False initially | Violation | Pass | Violation |

Probe runs use length one. Exit 0 denotes bounded success and 12 denotes a reported violation. Additional controls check a zero base with a one override, a seven base with a one override, and a finite domain at length ten. TLC and sTLA+ cannot enumerate Int. Both agree with Ridge and Apalache on the finite control.

### Why the reference fails here

In the [reference rules](https://github.com/apalache-mc/apalache/tree/67b8ec69d8b3d702ed9afcf6a4a086fe0ab3cb5f/tla-bmcmt/src/main/scala/at/forsyte/apalache/tla/bmcmt/rules), FunCtorRule.scala obtains candidate keys from arena membership pointers. There are no enumerated keys for Int. FunExceptRule.scala operates on the resulting relation. The exported counterexample has an empty finite map. This representation cannot stand for this total function.

* FunAppRule.scala lines 148–157 fall back to a value of the result type on an empty relation. support/DefaultValueFactory.scala lines 30–31 use integer 0. This can both reject true properties and accept false ones.
* FunExceptRuleWithArrays.scala does issue a store. FunAppRuleWithArrays.scala creates an unconstrained result cell and only performs its selection logic for a nonempty relation. An unconstrained result can violate both zero and nonzero equality claims in separate runs.
* [Issue 1798](https://github.com/apalache-mc/apalache/issues/1798) concerns this unsupported domain. Treat this as a reproducible limitation on a specific input class. Finite functions have a different behavior.

Ridge stores (default, overrides), with the default obtained from the constructor body. The override lookup takes precedence. The Ridge trace uses the private #ridgeTotal tag since standard finite ITF maps cannot encode infinite domains. It is not portable ITF. The constructor must be independent of its bound index. Equality requires equal defaults and equal values on the union of override keys. Changing a single point cannot change the default on infinitely many other points. For i ↦ i² and other index-dependent expressions, see the closure algorithm and differential results.

## 2. Symbolic finite keys

[DomainAlias](corpus/DomainAlias.tla) uses {0,x}. When x equals zero there is only one entry. The constructor branches on key presence and equality with existing keys, preserving guards. Equality compares graphs independently of insertion order. [TotalRecord](corpus/TotalRecord.tla) exercises nested record updates over an index-independent default. Guarded construction can grow exponentially. It has a budget and does not establish support for arbitrary functions.

## 3. Correlated reads in a map update

In the public APDieHarder model the amount poured depends on two lookups of the same state map. Combining separate lists of choices builds pairs from incompatible source states. Even if SMT later rules those pairs out, the intermediate product can exhaust the encoder budget.

For an unprimed update expression E and mutually exclusive source alternatives (gᵢ, fᵢ), evaluate E(fᵢ) under gᵢ, and merge identical results by disjunction. This preserves correlations and avoids forming the cross product. The fast path is limited to a single state variable, a map with several alternatives, an EXCEPT right-hand side and no active packed or cached evaluation. It does not sample the domain.

The intermediate checker exhausted its product budget at depth bound five in 12.37 seconds with 531248 KiB peak RSS. The optimized run completed in 0.06 seconds using 36240 KiB. These are single runs. Reporting a speedup ratio against an inconclusive result would be misleading. The upstream checkout originally also exposed a missing handling of CONSTANT substitutions and SPECIFICATION wrappers in Ridge.

## 4. Enabledness of a nondeterministic assignment

For finite x′ ∈ S, nonstuttering enabledness requires some allowed successor different from the current x, even if x itself is also allowed. The old deterministic substitution test did not cover this case. [FairChoice](corpus/FairChoice.tla) checks a structured record with both a stuttering and a changing successor. The weak property admits a two-edge cycle. The strong property excludes that cycle. TLC and sTLA+ agree. The rule applies to independent assignments, guards, UNCHANGED and supported disjunctions. General mutually dependent primed constraints still require a more general existential solver.

## 5. Function equality at a symbolic argument

[The encoder](checker/quantified.blood) compares domains before introducing a fresh index into a private copy of the value pool. It reuses application, updates and structural equality recursively. Nat restricts the quantified index to nonnegative integers. The result can refer to the current state and enclosing binders. Any new global definitions, invalid path or witness-only approximation prevent the encoder from claiming an exact answer. Nested quantifiers have a depth and formula size budget. [Curried](corpus/Curried.tla) checks two equivalent bodies and a third body that differs. [FunctionSet](corpus/FunctionSet.tla) checks that equivalent square functions contribute once to cardinality.

## 6. Fairness on a projection

[Enabledness](checker/fair.blood) uses the action relation on a private successor. It existentially binds the successor choices and requires a change in the specified projection. Occurrence uses the actual trace edge. Confusing the two would accept starvation on a run where a continuously enabled action never occurs. [FairDependent](corpus/FairDependent.tla) needs a primed field from another assignment. [FairPrefix](corpus/FairPrefix.tla) tests that the witness points back to the second state. This is a bounded lasso search.

## 7. Symbolic folds over filtered sets

A guarded family stores a sequence of values and inclusion conditions. Traversing the raw pool children processes both, and iterating over values alone counts aliases twice. The fold and cardinality now call the same representative function. For element i with guard gᵢ, take it when gᵢ holds and no earlier active element is equal. Under the complementary condition carry the prior accumulator forward unchanged. [GuardedFold](corpus/GuardedFold.tla) checks the count and the sum. Order-sensitive folds and nondeterministic choices need separate semantics. A large number of accumulator alternatives can exhaust the resource limit.

## Finite recursion and stable choices

[Recursive calls](checker/recursion.blood) use a table per lexical invocation. Keys are domain elements for functions and argument tuples for operators. A depth-first traversal evaluates dependencies before consumers, including references to larger indices. Active keys detect cycles. Completed keys retain their guarded alternatives. The ordinary expression cache is bypassed inside recursive evaluation because a frame carries bindings outside its cache key. This avoids substituting an arbitrary value at a recursion cutoff.

The [encoder](checker/lift.blood) interns concrete CHOOSE witness sets. Repeated occurrences share one SMT selector, including across states and different enumeration orders. This matters when Sum selects an element and removes that same element before recursing. [Trace evaluation](checker/tracee.blood) checks that the guards cover every permitted choice and that exactly one result is reachable. A trace of state variables alone cannot determine a genuinely ambiguous choice.

For ordinary single-error invariant checks an empty frontier triggers a separate exact enabledness search. Ridge requires a witness before reporting a deadlock. See the experiment and limits.

## Membership guards, mutual calls and higher-order folds

[Recursive constructors](checker/recursion.blood) reuse the first present representative of each key. A cached answer is evaluated under the constructor and key guards, independent of the caller. A recursive read combines the argument guard, key equality and membership. A possible missing key or cycle contributes an undefinedness condition for the solver. Rejecting every potential alias would discard valid functions such as [RecAlias](corpus/RecAlias.tla). Ignoring reachable missing keys would let [RecHole](corpus/RecHole.tla) pass.

A call back to an active lexical operator becomes a SelfCall when lowering. The frontend already handles mutual calls through inlining. For sets with symbolic membership, the evaluator now partitions the finite candidates before binding arguments. A single table can then share completed subcalls across possible subsets. Concrete recursion remains bounded. Both graph rows and possible argument combinations can grow exponentially.

[MapThenFoldSet](checker/mapfold.blood) lowers to the same recursive operator evaluator. It applies the supplied chooser to the remaining set and combines a mapped element with the recursively folded remainder. The order matters. With minimum selection, a digit operator and inputs 1, 2, 3, the answer is 321. Reversing the fold yields 123. See measurements and controls.

## Reproduction

Run `distribution/check.sh` on a provisioned test checkout. Run `distribution/examples.sh NAME` with a fresh name to compare [TLA+ Examples](https://github.com/tlaplus/Examples/tree/edebd2a47f09eb49e8c5a2fe6ea02259bed252f2/specifications). APHourClock and APDieHarder use the upstream models. DieHard adds type comments and names the unchanged pair in a typed tuple operator to disambiguate Snowcat tuple versus sequence inference. The transition relation is unchanged. The finite explicit checks explore the reachable graph while the symbolic commands use bounds ten, ten and five for DieHard, APHourClock and APDieHarder respectively. See measurements.

## Recursive projection and array reads

RecPrefix uses 19 possible keys. Materializing one map per subset exceeded the alternative budget. For a direct read or domain query, Ridge now retains membership guards, validates each live body and returns the selected values or the domain. RecHole must still report a potentially undefined application. For RecNat and RecInt only demanded concrete arguments are unfolded. An active cycle, 32 active calls or a 4096-call budget stops evaluation. This does not establish termination on the whole domain.

ArrayRows uses a symbolic integer to index a map of records containing sequences. The array stores row numbers, with zero reserved for a missing key or total default. The selected row points to existing structured values. A lookup outside the domain makes the path invalid only if the lookup is evaluated. The unguarded Unsafe control fails in all three modes. Apalache and Ridge report the bad value at depth zero. Explicit engines use -2 through 6 as initial inputs for ArrayRows and -2 through 19 for RecPrefix.

## Relational enabledness and lasso witnesses

EnabledBounds asks whether a successor greater than x and at most 2 exists. Ridge quantifies a fresh typed successor in the action predicate. The order check remains mandatory for Next. All three reference engines reject the original invariant query. For a separate temporal control, TLC and sTLA+ enumerate successors in 0..2 before comparing with x. This is equivalent on reachable states because x starts at zero and never decreases. Both explicit engines and Ridge satisfy Progress and refute Stuck. EnabledView exercises UNCHANGED on a derived expression.

ScalarLoop forces the distinction between an arbitrary repeated state and the back edge of a violating loop. For Miss, Z3 and cvc5 both export 0,1,2,1 with zero-based loopStart 1. Under Spec, both explicit engines return to their one-based state 2. With INIT and NEXT alone they also refute Reach by stuttering at 1. Ridge and Apalache pass Reach under direct Next without implicit stuttering. The fair Spec comparison is recorded separately.

ProjectedErrors compares the unordered set of failing projections. Apalache and Ridge each produce two initial witnesses with x equal to 2 and 3. The CLI override reduces Ridge to one error without replacing the view in JSON.
