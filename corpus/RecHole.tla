---- MODULE RecHole ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
F[i \in {j \in 0..3 : j # x}] == IF i = 0 THEN 1 ELSE F[i-1]+1
Inv == DOMAIN F = {j \in 0..3 : j # x}
====
