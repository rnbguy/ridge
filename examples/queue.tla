---- MODULE queue ----
EXTENDS Naturals

VARIABLE
  \* @type: Int;
  used

Capacity == 3
Init == used = 0

Enqueue == used <= Capacity /\ used' = used + 1
Dequeue == used > 0 /\ used' = used - 1
Next == Enqueue \/ Dequeue

Fits == used <= Capacity
====
