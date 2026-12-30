---- MODULE Shadow ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x' = x
Ok == x = 0
Unused == LET Ill == 1 + TRUE IN x
====
