---- MODULE ConstMask ----
EXTENDS Integers
CONSTANT
  \* @type: Int;
  K
VARIABLE
  \* @type: Int;
  x
ChooseParams == (K = 3 \/ K = 7)
Init == x = K
Next == UNCHANGED x
Good == x \in {3,7}
Bad == x = 3
====
