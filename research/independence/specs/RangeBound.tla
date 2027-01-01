---- MODULE RangeBound ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Int;
  x
Init == x \in 0..4
Next == UNCHANGED x
Inv == Cardinality({n \in 0..4 : n <= x /\ n < x}) = x
Neg == Cardinality({n \in 0..4 : n <= x /\ n < x}) = x+1
====
