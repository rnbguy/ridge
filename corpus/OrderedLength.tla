---- MODULE OrderedLength ----
EXTENDS Integers, Sequences
VARIABLES
  \* @type: Seq(Int);
  q,
  \* @type: Int;
  n
Init == q = <<0>> /\ n = 1
Next == \E a,b,c,d \in 0..1: q' = <<a,b,c,d>> /\ n' = 4
Inv == Len(q) = n /\ n > 0 /\ \A j \in DOMAIN q: q[j] >= 0
Bad == Len(q) <= 3
====
