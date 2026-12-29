---- MODULE RecNat ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x' = (x+1) % 8
Tri[i \in Nat] == IF i = 0 THEN 0 ELSE i + Tri[i-1]
Inv == /\ DOMAIN Tri = Nat
       /\ x \in DOMAIN Tri
       /\ 2 * Tri[x] = x * (x+1)
Bad == Tri[x] < 6
Unsafe == Tri[-1] = 0
====
