---- MODULE RelationWitness ----
EXTENDS Integers, Sequences
VARIABLE
  \* @type: Seq(Int);
  q
Init == q = <<0>>
Grow == \E n \in Nat: q'[1] = n /\ q' = <<n>>
Impossible == \E n \in Nat: q'[1] < 0 /\ q' = <<n>>
Next == IF q[1] = 0 THEN Grow ELSE UNCHANGED q
Inv == q[1] >= 0 /\ ENABLED Grow /\ ~ENABLED Impossible
Bad == q[1] < 1000
====
