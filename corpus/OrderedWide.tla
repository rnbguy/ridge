---- MODULE OrderedWide ----
EXTENDS Integers, FiniteSets
VARIABLES
  \* @type: Set(Int);
  s,
  \* @type: Int -> Set(Int);
  f
Init == s = {1} /\ f = [i \in {1} |-> {i}]
Move == /\ s' \in ({{}} \cup {{i}: i \in 1..14})
        /\ f' = [i \in s' |-> {i}]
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
