---- MODULE Standard ----
EXTENDS Integers, FiniteSets, Sequences
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == UNCHANGED x
Apply(F(_), y) == F(y)
OK == /\ x \in Nat
      /\ x \in Int
      /\ Apply(Cardinality, {x}) = 1
      /\ Len(<<x>>) = 1
====
