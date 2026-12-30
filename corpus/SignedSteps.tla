---- MODULE SignedSteps ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = -3
Next == x' = IF x < 3 THEN x+1 ELSE -3
Inv == /\ (x \div 2) * 2 + (x % 2) = x
       /\ x % 2 \in 0..1
Bad == x < 0
====
