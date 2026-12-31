---- MODULE RelationLayers ----
EXTENDS Integers, FiniteSets, Sequences
VARIABLE
  \* @type: Int -> Seq(Set(Int));
  f
Init == f = [j \in 1..2 |-> <<{j},{}>>]
Layer == /\ \A j \in DOMAIN f':
                 /\ Len(f'[j]) = 2
                 /\ \A i \in DOMAIN f'[j]:
                       /\ Cardinality(f'[j][i]) <= 1
                       /\ \A v \in f'[j][i]: v = i*j
         /\ DOMAIN f' = 1..2
Next == Layer
Safe == /\ DOMAIN f = 1..2
        /\ \A j \in DOMAIN f:
               /\ Len(f[j]) = 2
               /\ \A i \in DOMAIN f[j]: f[j][i] \subseteq {i*j}
Inv == Safe /\ ENABLED Layer
Bad == 4 \notin f[2][2]
Other == f[1][1] # {}
====
