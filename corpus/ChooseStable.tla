---- MODULE ChooseStable ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Pick(S) == CHOOSE i \in S : TRUE
Init == x = Pick({1,2})
Next == x' = Pick({2,1})
Inv == x = Pick({1,2})
Bad == x = 1
====
