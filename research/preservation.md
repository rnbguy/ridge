# Why a guarded view can preserve a trace

This note covers the local view change in [the planner](../checker/plan.blood). The claim is conditional on the source encoder correctly describing the transitions, the guards and the component equalities. It does not certify every Ridge lowering rule.

## One frame

Assume a live state variable has alternatives `(gᵢ, vᵢ)`. Exactly one distinct value is selected. Identical values may be coalesced by disjoining their guards. Interpret the guards under one fixed satisfying assignment.

For a finite set, define membership of a candidate x by

> member(x) = ∨ᵢ (gᵢ ∧ member(x, vᵢ)).

For a finite map with the same keys in every alternative, define the graph at key k by

> read(k) = y  iff  ∨ᵢ (gᵢ ∧ vᵢ[k] = y).

Let j be the selected index. Every disjunct except j is false. Membership agrees with vⱼ for every x, and every read agrees with vⱼ at its key. The same j works for every read and member query. Extensional equality gives the original value. Replacing each guard with an independent decision would break this proof. For example, two possible maps (0,0) and (1,1) would admit (0,1).

## Extending the prefix

Assume the original and factored representations describe the same possible histories through depth d, including the original selectors. The next transition reads equal values and uses the same fresh choices. Apply the one-frame argument to the resulting alternatives. Each original transition has its factored image. Conversely, retain the original selectors and recover one joint predecessor and successor from the factored frame. This gives both inclusions by induction, including a change back to an unfactored view. The policy changes which representation is used for future computation. It never rewrites an earlier assertion or forgets an earlier selector.

This argument needs total, consistent selectors on every live branch and height-correct guards. Different map domains, partially defined reads, non-extensional equality, extra constraints from inactive alternatives or a lossy witness exporter all require separate checks. An integer slot replacing a function table must have the exact domain and range, with one independent legal value per key.

## Evidence and limits

- The Blood tests enumerate 16 pairs of two-entry Boolean-valued maps and both selector choices. A seeded property test checks set membership equality with duplicate elements. A separate test checks a retained predecessor across two changes of representation.
- [SharedChoice](SharedChoice.tla) forces a joint choice, a dependent write and a reset. Coherent tests correlation and NoFour requires a realizable path. The explicit checkers can inspect all states.
- [Trace replay](../docs/adr/adr-0003-trace-replay.md) checks concrete histories. It cannot rule out a missing behavior on its own.

The proof covers exact re-expression. Deferring a read and later inventing a completion would need additional congruence and extension lemmas. A view used to close a loop would also need a lifting argument. The experimental policy leaves those cases outside its claim.
