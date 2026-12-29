---- MODULE OneOverride ----
EXTENDS Integers
VARIABLE
  \* @type: Int -> Int;
  f
Init == f = [[i \in Int |-> 0] EXCEPT ![0] = 1]
Next == UNCHANGED f
Inv == f[0] = 1 /\ f[1] = 0
Bad == f[0] = 0
====
