---- MODULE NoEffect ----
EXTENDS Integers,FiniteSets
VARIABLE
  \* @type: Int -> Int;
  f
Init == f = [j \in 1..3 |-> j]
Next == f' = [f EXCEPT ![4] = 9]
Good == f = [j \in 1..3 |-> j]
Bad == 4 \in DOMAIN f
====
