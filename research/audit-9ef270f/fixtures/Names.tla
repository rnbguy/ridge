---- MODULE Names ----
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == UNCHANGED x
Nat == {1}
LocalSet == {1}
Cardinality(s) == 3
MyCount(s) == 3
SetOK == x \in Nat
SetAlpha == x \in LocalSet
CountOK == Cardinality({x}) = 1
CountAlpha == MyCount({x}) = 1
====
