---- MODULE TupleAlias ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Int;
  x
Init == x \in 1..2
Next == UNCHANGED x
Good == Cardinality({{x,1},{1,x}}) = 1
Bad == Cardinality({{x,1},{1,x}}) = 2
====
