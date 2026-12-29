---- MODULE CurriedState ----
EXTENDS Integers
VARIABLE
  \* @type: Int -> (Int -> Int);
  f
Init == f = [i \in Int |-> [j \in Int |-> i-j]]
Next == UNCHANGED f
Inv == f[2][5] = -3 /\ f[4][1] = 3
Bad == f[2][5] = 3
====
