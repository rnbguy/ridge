---- MODULE Terminal ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x = 0 /\ x' = 1
After == x = 1
C == x <= 1
Live == []<>(x = 0)
====
