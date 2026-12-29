---- MODULE ComposeOps ----
EXTENDS Integers
Apply(F(_), v) == F(v)
Twice(G(_), v) == Apply(G, Apply(G, v))
Inc(v) == v+1
Flip(v) == ~v
Identity(v) == v
VARIABLE
  \* @type: Int;
  x
Init == x = 1
Next == UNCHANGED x
Inv == Twice(Inc,x) = x+2 /\ Twice(Flip,TRUE) /\ Identity(x) = x /\ Identity(TRUE)
Bad == Twice(Inc,x) = x+1
====
