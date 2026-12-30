---- MODULE IndexLogic ----
EXTENDS Integers
VARIABLE
  \* @type: Int -> Int;
  f
Init == f = [i \in Int |-> i+1]
Next == UNCHANGED f
Inv == /\ \A i \in Int: f[i] > i
       /\ \A i \in Nat: \E j \in Int: f[j] = i
Bad == \A i \in Int: f[i] > 0
====
