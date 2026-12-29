---- MODULE SquareRecord ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
F == [i \in Int |-> [sq |-> i*i, pos |-> i>0]]
Inv == F[x].sq >= 0 /\ (F[x].pos <=> x>0)
Bad == F[x].sq = 1
====
