---- MODULE GuardedRead ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
F == [i \in Nat |-> i+1]
G == [i \in Int |-> IF i >= 0 THEN F[i] ELSE 0]
Inv == G[x] >= 0 /\ (IF x >= 0 THEN F[x] = x+1 ELSE TRUE)
Bad == G[x] = 0
====
