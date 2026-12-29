---- MODULE RecOutside ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
F[i \in 1..3] == F[i-1]
Init == x = F[1]
Next == UNCHANGED x
Inv == x = 0
====
