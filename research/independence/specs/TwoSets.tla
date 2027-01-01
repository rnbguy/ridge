---- MODULE TwoSets ----
EXTENDS Integers, FiniteSets
VARIABLES
  \* @type: Set(Int);
  a,
  \* @type: Set(Int);
  b
Init == a \in SUBSET (1..8) /\ b \in SUBSET (1..8)
Next == UNCHANGED <<a,b>>
Meet(q) == (Cardinality(a) >= q /\ Cardinality(b) >= q) => a \cap b # {}
Safe == Meet(5)
Bug == Meet(4)
====
