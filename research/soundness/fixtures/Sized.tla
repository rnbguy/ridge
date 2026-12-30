---- MODULE Sized ----
EXTENDS Integers, Sequences, Apalache
VARIABLES
  \* @type: Seq(Int);
  q,
  \* @type: Seq(Int);
  r
Init == q = Gen(2) /\ r = Gen(4) /\ Len(q) = 0 /\ Len(r) = 0
Filled == q = Gen(2) /\ r = Gen(4) /\ Len(q) = 1 /\ Len(r) = 1 /\ q[1] = 7 /\ r[1] = 7
Distinct == q = Gen(2) /\ r = Gen(4) /\ Len(q) = 1 /\ Len(r) = 1 /\ q[1] = 7 /\ r[1] = 8
Next == UNCHANGED <<q,r>>
Eq == q = r
Both == q' = r'
NotDiff == ~(r' # q')
Mixed == q' = r
Reverse == r = q'
Literal == <<>> = r'
Diff == q' # r'
Choice == (IF Len(q) = 0 THEN q' ELSE r') = (IF Len(r) = 0 THEN r' ELSE q')
====
