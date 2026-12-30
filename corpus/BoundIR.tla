---- MODULE BoundIR ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Int;
  x
Init == x = 1
Next == x' = 3-x
Inv == /\ Cardinality({i+2*j: i \in {0,1}, j \in 1..2}) = 4
       /\ [a \in {1,2}, b \in {1,2} |-> a+2*b][x, x] = 3*x
Bad == [a \in 1..2, b \in 1..2 |-> a*b][x, x] < 4
====
