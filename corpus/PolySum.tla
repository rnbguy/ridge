---- MODULE PolySum ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Nat: x = n
Finite == x \in {0, 1, 2, 5, 120}
Next == UNCHANGED x
F[i \in Nat] == IF i = 0 THEN 0 ELSE F[i-1] + i*i
RECURSIVE G(_)
G(i) == IF i <= 2 THEN 9 ELSE G(i-1) + i*i*i - 3*i
Inv == /\ 6 * F[x] = x*(x+1)*(2*x+1)
       /\ IF x <= 2 THEN G(x) = 9 ELSE 4 * (G(x)-9) = x*x*(x+1)*(x+1)-6*x*(x+1)
Bad == F[x] < 583220
====
