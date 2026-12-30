---- MODULE Idle ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == UNCHANGED x
Copy == x' = x
Zero == x' = 0
Different == x' # x
One == x' = 1
Bad == x = 1
====
