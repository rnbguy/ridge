---- MODULE Backward ----
EXTENDS Integers
CONSTANTS
  \* @type: Int;
  K,
  \* @type: Int;
  L
VARIABLE
  \* @type: Int;
  x
ChooseParams == K = 3 /\ L = K+1
Init == x = L
Next == UNCHANGED x
Right == x = 4
Wrong == x = 5
====
