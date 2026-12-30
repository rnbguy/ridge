---- MODULE Conjuncts ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x \in 0..2
Nonzero == x \in 1..2
Small == x \in 0..1
Next == x' = x
Lower == x' = 0
Safe == x = 1
Bad == x = 0
SpecA == Nonzero /\ Small /\ Init /\ [][Next]_x
SpecB == Init /\ Small /\ Nonzero /\ [][Next]_x
SpecC == Safe /\ [][Next]_x /\ [][Lower]_x
SpecD == Safe /\ [][Lower]_x /\ [][Next]_x
====
