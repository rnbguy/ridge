---- MODULE OrderedLayers ----
EXTENDS Integers, FiniteSets, Sequences
VARIABLE
  \* @type: Int -> Seq(Set(Int));
  f
Init == f = [j \in 1..2 |-> <<{j},{}>>]
Layer == \E a \in SUBSET {1}, b \in SUBSET {2}, c \in SUBSET {2}, d \in SUBSET {4}:
           f' = [j \in 1..2 |-> IF j = 1 THEN <<a,b>> ELSE <<c,d>>]
Next == Layer
Safe == /\ DOMAIN f = 1..2
        /\ \A j \in DOMAIN f:
               /\ Len(f[j]) = 2
               /\ \A i \in DOMAIN f[j]: f[j][i] \subseteq {i*j}
Inv == Safe /\ ENABLED Layer
Bad == 4 \notin f[2][2]
Other == f[1][1] # {}
====
