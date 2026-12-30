---- MODULE Enabled ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x' = x + 1
Blocked == x > 0 /\ x' = 0
Avail == ENABLED Blocked
Act == x' > x
Safe == x >= 0
====
