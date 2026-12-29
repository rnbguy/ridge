---- MODULE RecGuard ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
S == {i \in 0..4 : i <= x}
F[i \in S] == IF i = 0 THEN 1 ELSE 2 * F[i-1]
Inv == /\ DOMAIN F = S
       /\ \A i \in S : F[i] = 2^i
Bad == 4 \notin DOMAIN F
====
