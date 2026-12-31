---- MODULE RelationWide ----
EXTENDS Integers, FiniteSets
VARIABLES
  \* @type: Set(Int);
  s,
  \* @type: Int -> Set(Int);
  f
Init == s = {1} /\ f = [i \in {1} |-> {i}]
Move == /\ DOMAIN f' = s'
        /\ \A i \in DOMAIN f': Cardinality(f'[i]) = 1 /\ i \in f'[i]
        /\ Cardinality(s') <= 1
        /\ s' \subseteq (1..14)
Next == Move
Safe == /\ DOMAIN f = s /\ Cardinality(s) <= 1
        /\ f = [i \in s |-> {i}]
        /\ f \in [s -> SUBSET (1..14)]
        /\ [f EXCEPT ![0] = {}] = f
        /\ \A i \in s: [f EXCEPT ![i] = {}][i] = {}
Inv == Safe /\ ENABLED Move
Bad == 14 \notin DOMAIN f
Other == s # {}
====
