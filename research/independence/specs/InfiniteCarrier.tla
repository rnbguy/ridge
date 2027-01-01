---- MODULE InfiniteCarrier ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == UNCHANGED x
Good == x = 0 /\ ~IsFiniteSet(Int) /\ ~IsFiniteSet(Nat)
Bad == x = 0 /\ IsFiniteSet(Nat)
====
