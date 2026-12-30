---- MODULE UnrollFree ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Nat: x = n
Finite == x \in {0, 1, 7, 120}
Next == UNCHANGED x
F[i \in Nat] == IF i = 0 THEN 7 ELSE F[i-1] + 2*i - 1
RECURSIVE G(_)
G(i) == IF i <= 0 THEN 7 ELSE (2*i - 1) + G(i-1)
Inv == F[x] = x*x + 7 /\ G(x) = F[x]
Bad == F[x] < 14407
====
