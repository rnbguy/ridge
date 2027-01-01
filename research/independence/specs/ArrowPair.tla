---- MODULE ArrowPair ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == UNCHANGED x
Equal == [{0} -> {0}] = [{0} -> {1}]
Unequal == [{0} -> {0}] # [{0} -> {1}]
====
