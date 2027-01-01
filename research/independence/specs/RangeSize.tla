---- MODULE RangeSize ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Int;
  n
Init == n \in 0..7
Next == UNCHANGED n
Good == Cardinality(2..n) = (IF n < 2 THEN 0 ELSE n-1)
Bad == Cardinality(2..n) = n-1
====
