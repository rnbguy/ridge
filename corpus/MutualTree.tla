---- MODULE MutualTree ----
EXTENDS Integers
RECURSIVE A(_, _), B(_, _)
A(n, a) == IF n = 0 THEN a ELSE B(n-1,a+1)
B(n, a) == IF n = 0 THEN a ELSE A(n-1,a+1) + B(n-1,0) - (n-1)
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x' = (x+1) % 6
Inv == A(x,2) = x+2 /\ B(x,1) = x+1
Bad == B(x,1) < 4
====
