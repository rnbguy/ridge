---- MODULE SquareDomain ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
F == [i \in Nat |-> i*i]
G == [F EXCEPT ![-2] = 100]
Inv == DOMAIN F = Nat /\ (x \in DOMAIN G <=> x >= 0) /\ G = F
Bad == DOMAIN F = Int
====
