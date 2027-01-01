---- MODULE TwoSetsExtra ----
EXTENDS Integers, FiniteSets
VARIABLES
  \* @type: Set(Int);
  a,
  \* @type: Set(Int);
  b,
  \* @type: Int -> Int;
  log
Init == a \in SUBSET (1..8) /\ b \in SUBSET (1..8) /\ log = [i \in 1..1 |-> 0]
Next == a'=a /\ b'=b /\ log' = [log EXCEPT ![1] = 0]
Meet(q) == (Cardinality(a) >= q /\ Cardinality(b) >= q) => a \cap b # {}
Safe == Meet(5)
Bug == Meet(4)
====
