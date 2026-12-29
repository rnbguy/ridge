---- MODULE RecPrefix ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
S == {i \in 0..18 : i <= x}
F[i \in S] == IF i = 0 THEN 1 ELSE 1 + F[i-1]
Inv == /\ DOMAIN F = S
       /\ Cardinality(DOMAIN F) = Cardinality(S)
       /\ \A i \in S : F[i] = i+1
Bad == 6 \notin DOMAIN F \/ F[6] = 6
====
