---- MODULE Params ----
EXTENDS Integers
CONSTANT
  \* @type: Int;
  K
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x' = x
Good == x = 0
Jump == x' = K
Base == K = 0
Changed == K = 1
View == x = 0
Project == x > 0
====
