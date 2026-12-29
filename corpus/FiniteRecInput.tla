---- MODULE FiniteRecInput ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x \in 0..100
Next == UNCHANGED x
RECURSIVE F(_)
F(i) == IF i <= 0 THEN 0 ELSE i + F(i - 1)
Inv == 2*F(x) = x*(x+1)
Bad == F(x) < 5050
====
