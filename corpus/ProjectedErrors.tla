---- MODULE ProjectedErrors ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x \in 0..3
Next == UNCHANGED x
View == x
Inv == x < 2
====
