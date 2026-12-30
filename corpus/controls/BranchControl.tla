---- MODULE BranchControl ----
EXTENDS RelationBranches
A == x' \in 1..2 /\ q' = <<x'>> /\ Pick
B == x' \in 3..4 /\ q' = <<x'>> /\ Bind
C == x' = x+1 /\ q' = <<x'>> /\ Open
Step == A \/ B \/ (x' \in 1..6 /\ q' = <<x'>> /\ Open)
OK == q[1] = x /\ ENABLED A /\ ENABLED B /\ ENABLED C
====
