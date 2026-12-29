---- MODULE MutualSet ----
EXTENDS Integers, FiniteSets
RECURSIVE Even(_), Odd(_)
Drop(S) == S \ {CHOOSE i \in S : TRUE}
Even(S) == IF S = {} THEN TRUE ELSE Odd(Drop(S))
Odd(S) == IF S = {} THEN FALSE ELSE Even(Drop(S))
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
S == {i \in 1..4 : i <= x}
Inv == Even(S) = (Cardinality(S) % 2 = 0) /\ Odd(S) = ~Even(S)
Bad == Even(S)
====
