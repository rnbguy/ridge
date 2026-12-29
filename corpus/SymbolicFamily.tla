---- MODULE SymbolicFamily ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
A == {0,x,1}
B == {x,2}
C == {i \in A : i >= x}
D == {i+1 : i \in C}
Inv == (A \cap B) \cup (A \ B) = A
       /\ Cardinality(A \cap B) = 1
       /\ x+1 \in D
       /\ (\A i \in D : i > x)
       /\ UNION {C, A \ C} = A
       /\ Cardinality(C) = Cardinality(D)
Bad == x \in A \ B
====
