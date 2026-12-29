---- MODULE FunctionSet ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
F == [i \in Int |-> i*i]
G == [j \in Int |-> j^2]
H == [i \in Int |-> i*i+1]
Inv == Cardinality({F,G,H}) = 2 /\ F \in [Int -> Nat] /\ H \in [Int -> Nat]
Bad == F \in [Nat -> Nat]
====
