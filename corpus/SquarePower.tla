---- MODULE SquarePower ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
F == [i \in Int |-> i^2]
R == [i \in Int |-> i % 3]
Q == [i \in Int |-> i \div 3]
Inv == F[x] = x*x /\ 3*Q[x] + R[x] = x /\ R[-2] = 1
Bad == R[x] = 0
====
