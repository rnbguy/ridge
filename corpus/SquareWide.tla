---- MODULE SquareWide ----
EXTENDS Integers
VARIABLE
  \* @type: Int -> Int;
  f
Init == f = [i \in Int |-> i*i]
Next == UNCHANGED f
Inv == f[4000000000] = 16000000000000000000 /\ f[-4000000000] = f[4000000000]
Bad == f[4000000000] < 0
====
