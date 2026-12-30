---- MODULE RelationFresh ----
EXTENDS Integers
VARIABLES
 \* @type: Seq(Int);
 q,
 \* @type: Seq(Int);
 r
Init == q = <<0>> /\ r = <<0>>
\* @type: Seq(Int) => Bool;
Choice(s) == \E a \in {1,2}: s'[1] = a /\ s' = <<a>>
Next == Choice(q) /\ Choice(r)
Inv == (q[1] \in 0..2) /\ (r[1] \in 0..2)
Bad == q = r
====
