---- MODULE RecCapture ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x' = (x+1) % 4
F[i \in 0..4] == IF i = 4 THEN x ELSE F[i+1]+1
Inv == F[0] = x+4 /\ F[4] = x
Bad == F[0] < 6
====
