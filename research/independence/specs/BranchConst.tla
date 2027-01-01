---- MODULE BranchConst ----
EXTENDS Integers
CONSTANTS
  \* @type: Int;
  N,
  \* @type: Int;
  flag
VARIABLE
  \* @type: Int;
  x
ChooseParams == N \in {3,7} /\ flag = (IF N = 3 THEN 0 ELSE 1)
Init == x = 0
Next == UNCHANGED x
Small == x = 0 /\ N = 3
Link == ~(N = 3 /\ flag = 1)
====
