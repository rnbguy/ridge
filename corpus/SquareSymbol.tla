---- MODULE SquareSymbol ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
F == [i \in Int |-> i * i]
G == [F EXCEPT ![x] = 99]
H == [G EXCEPT ![0] = 42]
Inv == F[x] >= 0 /\ G[x] = 99 /\ G[x+1] = (x+1)*(x+1) /\ H[0] = 42 /\ H[x] = (IF x = 0 THEN 42 ELSE 99)
Bad == F[x] = 0
====
