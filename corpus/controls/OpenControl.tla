---- MODULE OpenControl ----
EXTENDS RelationOpen
FiniteStep == (box' \in [n: {1,2,100,101}, ready: BOOLEAN] /\ Open) \/ UNCHANGED box
====
