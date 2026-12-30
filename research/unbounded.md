# Recursion and successor constraints

The [four-engine table](../evidence/semantics/unbounded.tsv) contains 14 new cases. A tool with an unresolved result supplies no comparable answer. Run the Blood parity program with semantic to exercise the local cases and CLI contracts, or differential for the cross-engine suite. Use a fresh directory for each run.

## Integer recurrences

For a fixed base value c at m, assume the recursive branch is

    F(n) = F(n-1) + a*n + b

Then for n ≥ m, with k = n-m,

    2 F(n) = 2 c + a k (n+m+1) + 2 b k.

Substitution at m gives the base. Subtracting the expression at n-1 yields twice the required increment. The product k(k+2m+1) is even. Ridge therefore constrains an integer result by this equation, avoiding division in the main SMT context. The same derivation works for negative slopes. Concrete evaluation uses checked arithmetic. In a quantified scope the expression stays inline.

The [recognizer](../checker/summation.blood) checks the source binder and recursive identity, the unit predecessor, the slope and the coefficient of the recursive result. It handles unary operators and direct reads of recursive functions on Nat or Int. A base test using equality requires coverage of the lower boundary. A less-than-or-equal test returns the base below the cutoff. Steps outside the [polynomial fragment](sized.md), different strides and unsupported base expressions retain the guarded evaluator. Its depth and call limits still apply. The model checker's transition bound remains independent of recursion depth.

In UnrollFree both forms compute n²+7 on Nat. The upper-bound property fails from n=120 onward. The unbounded run produced n=121. On the finite control with 0, 1, 7 and 120, both explicit tools confirm the invariant and find a violation of the strict bound. Apalache rejects the recursion. Unit tests compare the arithmetic formula with iteration at 453 inputs and check rejection of a different callee, a stride of two and a varying multiplier. They also check acceptance of a quadratic increment.

## Structured relations

Run RelationShapes with --relational --exact-deadlock. A necessary length equality determines the number of sequence elements. A domain equality fixes a map's keys. A subset constraint yields a membership bit per possible element. Other conjuncts constrain the generated leaves. No finite range for the integer elements is guessed. Both Next and ENABLED use this representation, with independent existential scopes for enabledness.

From any source there are exactly three successors. If the sole set element is n, the sequence is <<n,n+1>> and the map carries the same two values. In OrderedShapes an explicit choice of n gives the same successors. All four tools agree on that control. Only Ridge completes the original order-independent pair. RelationWitness exercises a state-dependent conditional, a natural witness and a negative enabledness check.

The [updated encodings](sized.md) support symbolic integer sequence lengths and guarded finite carriers. The arena retains its 4096-element limit on concrete shapes. Unspecified key domains, general comprehensions and negated generators remain open.

## Types, JSON and CLI

- Both nullary annotation forms in typing/BadType and typing/Nullary now reject an integer result declared Boolean. Snowcat reports the same rejection.
- LocalOps passes an operator capturing a parameter through a higher-order call. Both Ridge and Apalache JSON exports reproduce the source invariant and the depth-two counterexample when imported by Ridge. [Simultaneous constructor bindings](sized.md) now work. Recursive local JSON definitions and general binder patterns remain open.
- ITF serialization follows inferred element types through tuples and maps. The tracee contract checks a computed sequence, including its values, on the structured counterexample.
- SetMachine exercises Set(Int) VMT declarations and pointwise membership, union, difference and subset constraints. An SMT array models membership. An existential interval encloses every present index in the initial and next states. Every finite integer set admits such bounds and any set inside an integer interval is finite. Z3 accepts the initial state plus one transition and rejects both removal of 1 and inclusion of 2 in the successor. This checks the formulas directly. Portability to other VMT consumers, sets of products, sequence variables and general maps remains open.
