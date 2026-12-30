---- MODULE Local ----
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == UNCHANGED x
Nat == {1}
Int == {2}
Cardinality(S) == 3
Apply(F(_), y) == F(y)
SetOK == x \in Nat
IntOK == x \in Int
CountOK == Cardinality({x}) = 1
Indirect == Apply(Cardinality, {x}) = 1
\* @type: Seq(Int);
Items == <<x>>
LocalOK == LET Len(s) == 7 IN Len(Items) = 1
Control == /\ x \notin Nat
           /\ x \notin Int
           /\ Cardinality({x}) = 3
====
