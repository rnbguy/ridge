---- MODULE DomainAlias ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
F == [i \in {0,x} |-> i+1]
G == [F EXCEPT ![x] = 9]
Inv == Cardinality(DOMAIN G) = (IF x = 0 THEN 1 ELSE 2)
       /\ G[x] = 9 /\ G[0] = (IF x = 0 THEN 9 ELSE 1)
Bad == G[0] = 1
====
