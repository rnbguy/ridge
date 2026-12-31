---- MODULE OrderedNested ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Set(Set(Int));
  s
Init == s = {{0},{1}}
Groups == /\ s' \in SUBSET (SUBSET (0..2))
          /\ \A a \in s': Cardinality(a) = 1 /\ a \subseteq (0..2)
          /\ Cardinality(s') = 2
Impossible == Groups /\ \A a \in s': 0 \in a
Next == Groups
Safe == /\ Cardinality(s) = 2 /\ Cardinality(UNION s) = 2
        /\ \A a \in s: a \subseteq (0..2) /\ Cardinality(a) = 1
Inv == Safe /\ ENABLED Groups /\ ~ENABLED Impossible
Bad == {2} \notin s
Other == {0} \in s
====
