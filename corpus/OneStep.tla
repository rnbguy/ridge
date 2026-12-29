---- MODULE OneStep ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Before == x = 0
Act == x' = x + 1
Blocked == x > 0 /\ Act
After == x = 1
Wrong == x = 0
====
