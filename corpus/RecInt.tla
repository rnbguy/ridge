---- MODULE RecInt ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = -3
Next == x' = IF x = 3 THEN -3 ELSE x+1
Abs[i \in Int] == IF i < 0 THEN Abs[-i] ELSE i
Inv == /\ DOMAIN Abs = Int
       /\ Abs[x] >= 0
       /\ Abs[x]*Abs[x] = x*x
Bad == Abs[x] > 0
====
