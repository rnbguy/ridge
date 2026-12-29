---- MODULE EnabledView ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x' \in 0..3
Parity == x % 2
Advance == x' \in 0..3 /\ x' > x /\ UNCHANGED Parity
Inv == (ENABLED Advance) <=> (x < 2)
Bad == ENABLED Advance
Progress == WF_x(Advance) => <>(x >= 2)
Stuck == WF_Parity(Advance) => <>(x >= 2)
====
