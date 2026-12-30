---- MODULE Binding ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x' = x
Good == x = 0
Wrap == Good
Forward == Next
AtOne == x = 1
SetOne == x' = 1
Spec == Init /\ [][Next]_x
====
