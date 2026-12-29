---- MODULE OtherDefault ----
EXTENDS Integers
VARIABLE
  \* @type: Int -> Int;
  f
Init == f = [[i \in Int |-> 7] EXCEPT ![3] = 1]
Next == UNCHANGED f
Inv == f[3] = 1 /\ f[0] = 7
Bad == f[3] = 7
====
