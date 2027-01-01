---- MODULE AssumeGuard ----
EXTENDS Integers
CONSTANT
  \* @type: Int;
  N
ASSUME N > 1
ChooseParams == N \in {0,2}
VARIABLE
  \* @type: Int;
  x
Init == x = N
Next == UNCHANGED x
Right == x = 2
Wrong == x = 0
====
