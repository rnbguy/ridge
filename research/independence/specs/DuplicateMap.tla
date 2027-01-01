---- MODULE DuplicateMap ----
EXTENDS Integers,FiniteSets
VARIABLES
  \* @type: Int;
  k,
  \* @type: Int -> Int;
  f
Init == k \in 1..2 /\ f = [j \in {1,k} |-> j]
Next == f' = [f EXCEPT ![1] = 8, ![k] = 5] /\ k' = k
Good == (k = 1) => f[1] /= 8
Bad == (k = 1) => f[1] /= 5
====
