---- MODULE IndexedIdentity ----
EXTENDS Integers
\* @type: (a27) => a27;
Id(v) == v
VARIABLE
  \* @type: Int;
  x
Init == x = Id(2)
Next == x' = Id(x)
Inv == Id(TRUE) /\ Id(x) = 2
====
