---- MODULE GenSeq ----
EXTENDS Integers, Sequences, Apalache
VARIABLES
  \* @type: Seq(Int);
  q,
  \* @type: Seq(Int);
  r
Init == q = Gen(2) /\ r = Gen(2) /\ Len(q) = 0 /\ Len(r) = 0
Next == UNCHANGED <<q,r>>
Eq == q = r
PrimeEq == q' = r'
NotDiff == ~(q' # r')
Diff == q' # r'
====
