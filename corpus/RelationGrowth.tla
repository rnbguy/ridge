---- MODULE RelationGrowth ----
EXTENDS Integers, Sequences, Apalache
VARIABLE
  \* @type: Seq(Int);
  q
Init == q = Gen(1)
Finite == q \in {<<>>, <<0>>}
Next == q' = <<0,7>>
Inv == Len(q) <= 1 \/ \A i \in DOMAIN q: i <= 1
Safe == \A i \in DOMAIN q: i <= 2
====
