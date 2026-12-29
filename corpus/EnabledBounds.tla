---- MODULE EnabledBounds ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x' \in 0..3 /\ x' >= x
Advance == x' > x /\ x' <= 2
Inv == (ENABLED Advance) <=> (x < 2)
Bad == ENABLED Advance
Progress == WF_x(Advance) => <>(x >= 2)
Stuck == SF_x(Advance) => <>(x = 3)
====
