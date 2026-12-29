---- MODULE RecAlias ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
F[i \in {0,x}] == IF i = 0 THEN 7 ELSE F[0]+i
Inv == /\ F[x] = 7+x
       /\ Cardinality(DOMAIN F) = IF x = 0 THEN 1 ELSE 2
Bad == F[x] = 7
====
