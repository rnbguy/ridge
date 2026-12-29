---- MODULE DeadRecord ----
EXTENDS Integers
VARIABLE
  \* @type: {n: Int};
  s
Init == s = [n |-> 0]
Next == s.n < 2 /\ s' = [n |-> s.n+1]
Inv == s.n <= 2
====
