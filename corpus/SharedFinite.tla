---- MODULE SharedFinite ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Allowed == \E n \in 0..2: x = n
Pick == \E n \in 0..2: x' = n
Init == Allowed /\ x = 1
Next == Pick /\ x' = 2
Inv == x \in {1, 2}
Bad == x < 2
====
