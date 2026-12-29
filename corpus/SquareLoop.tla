---- MODULE SquareLoop ----
EXTENDS Integers
VARIABLE
  \* @type: Int -> Int;
  f
Init == f = [i \in Int |-> i * i]
Next == f' = [j \in Int |-> j*j + 0]
Inv == f[-3] = 9 /\ f[0] = 0 /\ f[4] = 16
Event == <> (f[2] = 0)
Bad == f[2] = 0
====
