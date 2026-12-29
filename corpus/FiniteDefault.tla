---- MODULE FiniteDefault ----
EXTENDS Integers
VARIABLE
  \* @type: Int -> Int;
  f
Init == f = [[i \in 0..5 |-> 7] EXCEPT ![3] = 1]
Next == UNCHANGED f
Inv == f[3] = 1 /\ f[0] = 7
Bad == f[3] = 7
====
