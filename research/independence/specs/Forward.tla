---- MODULE Forward ----
EXTENDS Integers
CONSTANTS
  \* @type: Int;
  K,
  \* @type: Int;
  L
VARIABLE
  \* @type: Int;
  x
ChooseParams == L = K+1 /\ K = 3
Init == x = L
Next == UNCHANGED x
Right == x = 4
Wrong == x = 5
====
