---- MODULE CounterStop ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x < 2 /\ x'=x+1
Reach == x <= 2
Fails == x < 2
====
