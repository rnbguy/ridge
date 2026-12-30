---- MODULE BoxControl ----
EXTENDS RelationBox
A == Step /\ Move
B == box' = [n |-> box.n+1, ready |-> TRUE] /\ Open
C == box' = box /\ Impossible
OK == ((ENABLED A) <=> (box.n = 0)) /\ ENABLED B /\ ~ENABLED C
Disabled == ENABLED A
Fair == WF_box(A) => <>box.ready
Unfair == WF_box(C) => <>box.ready
====
