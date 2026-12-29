---- MODULE BranchStop ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x = 0 /\ x' \in {0, 1}
Inv == x \in {0, 1}
CanMove == ENABLED Next
====
