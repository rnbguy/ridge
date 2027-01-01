---- MODULE PartialSink ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x \in 0..1
Next == x = 0 /\ x' = 0
Inv == x \in 0..1
CanMove == ENABLED Next
====
