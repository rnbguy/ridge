---- MODULE RecArgs ----
EXTENDS Integers
RECURSIVE Add(_, _)
Add(n, acc) == IF n = 0 THEN acc ELSE Add(n-1, acc+1)
VARIABLE
  \* @type: Int;
  x
Init == x = 1
Next == x' = (x+1) % 4
Inv == Add(3,x) = x+3 /\ Add(x,3) = 3+x
Bad == Add(3,x) < 6
====
