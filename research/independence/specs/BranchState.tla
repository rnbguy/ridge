---- MODULE BranchState ----
EXTENDS Integers
VARIABLES
  \* @type: Int;
  N,
  \* @type: Int;
  flag,
  \* @type: Int;
  x
Init == N \in {3,7} /\ flag = (IF N = 3 THEN 0 ELSE 1) /\ x = 0
Next == UNCHANGED <<N,flag,x>>
Small == x = 0 /\ N = 3
Link == ~(N = 3 /\ flag = 1)
====
