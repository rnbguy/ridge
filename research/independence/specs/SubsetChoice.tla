---- MODULE SubsetChoice ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Set(Int);
  x
Init == x \in SUBSET (1..6)
Next == UNCHANGED x
Disjoint == x \cap ((1..6) \ x) = {}
Full == Cardinality(x) < 6
====
