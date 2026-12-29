---- MODULE RecCycle ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
F[i \in 0..1] == F[1-i]
Init == x = F[0]
Next == UNCHANGED x
Inv == x = 0
====
