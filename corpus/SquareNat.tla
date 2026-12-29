---- MODULE SquareNat ----
EXTENDS Integers
VARIABLE
  \* @type: Int -> Int;
  f
Init == f = [i \in Nat |-> i * i]
Next == UNCHANGED f
Inv == f[3] = 9 /\ f[0] = 0 /\ f[4] = 16
Bad == f[2] = 0
====
