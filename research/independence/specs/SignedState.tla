---- MODULE SignedState ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = -7
Next == UNCHANGED x
Good == x \div 3 = -3 /\ x % 3 = 2
Bad == x \div 3 = -2
====
