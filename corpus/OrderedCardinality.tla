---- MODULE OrderedCardinality ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Set(Int);
  s
Init == s = {0}
Pair == /\ s' \in SUBSET (0..3) /\ 2 = Cardinality(s') /\ 0 \in s'
Small == /\ s' \in SUBSET (0..3) /\ 2 > Cardinality(s')
Impossible == /\ s' \in SUBSET (0..3) /\ Cardinality(s') = 2 /\ \A i \in s': i = 0
Next == Pair \/ Small
Inv == /\ s \subseteq (0..3) /\ Cardinality(s) <= 2
       /\ (Cardinality(s) = 2 => 0 \in s)
       /\ ENABLED Pair /\ ENABLED Small /\ ~ENABLED Impossible
Bad == 3 \notin s
Nonempty == s # {}
Singleton == Cardinality(s) < 2
====
