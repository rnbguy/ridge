---- MODULE RelationUniverse ----
EXTENDS Integers, Sequences
VARIABLES
  \* @type: Seq(Int);
  q,
  \* @type: Seq(Int);
  r
Init == q \in Seq(Int) /\ r = q
Next == /\ UNCHANGED q
        /\ r' \in Seq(Int)
        /\ Len(q) = Len(r')
        /\ \A i \in DOMAIN r': r'[i] >= 1
Inv == Len(q) >= 0 /\ Len(q) = Len(r)
Bad == q = r
====
