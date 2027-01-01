---- MODULE LoopClaim ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x' \in 0..1
Live == []<>(x = 1)
====
