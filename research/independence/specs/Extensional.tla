---- MODULE Extensional ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Int;
  x
Init == x \in 1..3
Next == UNCHANGED x
One == CHOOSE i \in 1..4 : i > x
Two == CHOOSE j \in {4,3,2,1} : j >= x+1
Good == One = Two /\ One \in (x+1)..4
Bad == One <= x
====
