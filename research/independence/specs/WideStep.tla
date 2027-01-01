---- MODULE WideStep ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == IF x = 0 THEN (x' \in 0..10 /\ x' + 1 = 7) ELSE UNCHANGED x
Good == x \in {0,6}
Bad == x /= 6
====
