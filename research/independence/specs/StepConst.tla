---- MODULE StepConst ----
EXTENDS Integers
CONSTANT
  \* @type: Int;
  N
VARIABLE
  \* @type: Int;
  x
ChooseParams == N \in {3,7}
Init == x = 0
Next == IF x = 0 THEN x' = N ELSE UNCHANGED x
Stable == x = 0 \/ x = N
Small == x < 5
====
