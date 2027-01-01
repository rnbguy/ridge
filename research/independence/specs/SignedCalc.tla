---- MODULE SignedCalc ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = -7
Next == UNCHANGED x
Floor == (-7) \div 3 = -3 /\ (-7) % 3 = 2
Dynamic == x \div 3 = -3 /\ x % 3 = 2
Trunc == (-7) \div 3 = -2
====
