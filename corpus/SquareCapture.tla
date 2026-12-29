---- MODULE SquareCapture ----
EXTENDS Integers
VARIABLES
  \* @type: Int;
  x,
  \* @type: Int -> Int;
  f
Init == x = 2 /\ f = [i \in Int |-> i*i]
Next == x' = x+1 /\ f' = [i \in Int |-> i+x]
Inv == IF x = 2 THEN f[3] = 9 ELSE f[3] = x+2
Bad == f[3] = x+3
====
