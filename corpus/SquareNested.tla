---- MODULE SquareNested ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
F == [i \in Int |-> [j \in Int |-> IF j < 0 THEN i*j ELSE j*j]]
Inv == F[x][-1] = 0-x /\ F[x][2] = 4
Bad == F[x][2] = x
====
