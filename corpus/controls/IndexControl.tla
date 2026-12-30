---- MODULE IndexControl ----
EXTENDS IndexLogic
Start == f = [i \in -8..8 |-> i+1]
OK == /\ \A i \in -8..8: f[i] > i
      /\ \A i \in 0..9: \E j \in -8..8: f[j] = i
====
