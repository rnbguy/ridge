---- MODULE RelationLength ----
EXTENDS Integers, Sequences
VARIABLES
  \* @type: Seq(Int);
  q,
  \* @type: Int;
  n
Init == q = <<0>> /\ n = 1
Next == /\ \A i \in 1..n': q'[i] >= 0
        /\ n' > 0
        /\ Len(q') = n'
Inv == Len(q) = n /\ n > 0 /\ \A j \in DOMAIN q: q[j] >= 0
Bad == Len(q) <= 3
Impossible == Len(q') < 0
Available == ~ENABLED Impossible
Equal == (q = <<0>>) => Len(q) = 1
Large == Len(q) <= 4096
====
