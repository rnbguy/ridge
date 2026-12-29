---- MODULE SquareType ----
EXTENDS Integers
VARIABLE
  \* @type: Int -> Bool;
  f
Init == f = [i \in Int |-> i * i]
Next == UNCHANGED f
Inv == f[-3] = 9 /\ f[0] = 0 /\ f[4] = 16
Bad == f[2] = 0
====
