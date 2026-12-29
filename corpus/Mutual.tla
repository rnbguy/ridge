---- MODULE Mutual ----
EXTENDS Integers
RECURSIVE Even(_), Odd(_)
Even(n) == IF n = 0 THEN TRUE ELSE Odd(n-1)
Odd(n) == IF n = 0 THEN FALSE ELSE Even(n-1)
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x' = (x+1) % 8
Inv == /\ Even(x) = (x % 2 = 0)
       /\ Odd(x) = ~Even(x)
Bad == ~Odd(x)
====
