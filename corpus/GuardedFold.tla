---- MODULE GuardedFold ----
EXTENDS Integers, FiniteSets, Apalache
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
Count(acc, v) == acc + 1
Add(acc, v) == acc + v
A == {0, 1, x}
B == {i \in A : i >= x}
Inv == /\ ApaFoldSet(Count, 0, A) = Cardinality(A)
       /\ ApaFoldSet(Count, 0, B) = Cardinality(B)
       /\ ApaFoldSet(Add, 0, A) = (IF x \in {0, 1} THEN 1 ELSE 1+x)
Bad == ApaFoldSet(Count, 0, B) = 1
====
