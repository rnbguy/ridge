---- MODULE RelationCardinality ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Set(Int);
  s
Init == s = {0}
Legal(t) == \A i \in t: 0 <= i /\ i <= 3
Pair == /\ Legal(s') /\ 2 = Cardinality(s') /\ 0 \in s'
Small == /\ 2 > Cardinality(s') /\ Legal(s')
Impossible == /\ Cardinality(s') = 2 /\ \A i \in s': i = 0
Next == Pair \/ Small
Inv == /\ Legal(s) /\ Cardinality(s) <= 2
       /\ (Cardinality(s) = 2 => 0 \in s)
       /\ ENABLED Pair /\ ENABLED Small /\ ~ENABLED Impossible
Bad == 3 \notin s
Nonempty == s # {}
Singleton == Cardinality(s) < 2
====
