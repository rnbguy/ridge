---- MODULE Override ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x' = x
Jump == x' = 1
Good == x = 0
Bad == x = 1
Wrap == Good
Step == Next
====
