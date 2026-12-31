---- MODULE Selection ----
EXTENDS Integers, Sequences
VARIABLES a, b
Keeps(i,j) == ENABLED (a' = i /\ b' = j /\ UNCHANGED SelectSeq(<<1,2,3>>, LAMBDA v : v = a))
====
