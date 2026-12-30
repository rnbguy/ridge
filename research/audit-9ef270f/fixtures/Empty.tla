---- MODULE Empty ----
EXTENDS Integers, Sequences
VARIABLES
  \* @type: Seq(Int);
  q,
  \* @type: Seq(Int);
  r
Init == q = <<>> /\ r = <<>> /\ Len(q) = 0 /\ Len(r) = 0
Next == UNCHANGED <<q,r>>
Eq == q = r
PrimeEq == q' = r'
NotDiff == ~(q' # r')
Diff == q' # r'
====
