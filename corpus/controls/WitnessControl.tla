---- MODULE WitnessControl ----
EXTENDS RelationWitness
Small == {0,1,999,1000,1001}
A == \E n \in Small: q' = <<n>> /\ q'[1] = n
B == \E n \in Small: q' = <<n>> /\ q'[1] < 0
Step == IF q[1] = 0 THEN A ELSE UNCHANGED q
OK == q[1] >= 0 /\ ENABLED A /\ ~ENABLED B
====
