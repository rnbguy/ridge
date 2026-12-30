---- MODULE UnusedError ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x' = 1 - x
Safe == x = 0
Initial == x = 1
Act == x' # x
BrokenEdge == UNCHANGED x
Live == []<>(x = 2)
Returns == []<>(x = 0)
Range == x >= 0
Bogus == 1 + TRUE
====
