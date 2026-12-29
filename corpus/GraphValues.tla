---- MODULE GraphValues ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
F == [i \in Int |-> [tags |-> {x,i}, ok |-> i >= x]]
G == [j \in Int |-> [ok |-> x <= j, tags |-> {j,x,j}]]
Inv == F = G /\ F[x].ok /\ Cardinality(F[x].tags) = 1
Bad == F = [G EXCEPT ![0] = [ok |-> FALSE, tags |-> {1}]]
====
