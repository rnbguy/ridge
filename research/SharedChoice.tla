---- MODULE SharedChoice ----
EXTENDS Integers
VARIABLES
  \* @type: Int -> Int;
  f,
  \* @type: Int;
  stage

D == 0..1
Pair(n) == [i \in D |-> n]
Init == /\ f = Pair(0)
        /\ stage = 0

Next == \/ /\ stage = 0
           /\ \E n \in 0..3 : f' = Pair(n)
           /\ stage' = 1
        \/ /\ stage = 1
           /\ f' = [f EXCEPT ![0] = @ + 1]
           /\ stage' = 2
        \/ /\ stage = 2
           /\ f' = Pair(0)
           /\ stage' = 0

Coherent == IF stage = 2 THEN f[0] = f[1] + 1 ELSE f[0] = f[1]
NoFour == f[0] < 4
====
