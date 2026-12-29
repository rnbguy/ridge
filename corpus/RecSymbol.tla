---- MODULE RecSymbol ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Nat: n <= 12 /\ x = n
Finite == x \in 0..12
Wide == \E n \in Nat: x = n
Next == UNCHANGED x
Tri[i \in Nat] == IF i = 0 THEN 0 ELSE i + Tri[i-1]
RECURSIVE Sum(_)
Sum(i) == IF i = 0 THEN 0 ELSE i + Sum(i-1)
Inv == 2 * Tri[x] = x * (x+1) /\ Sum(x) = Tri[x]
Bad == Tri[x] < 78
====
