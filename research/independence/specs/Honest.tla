---- MODULE Honest ----
EXTENDS Integers, FiniteSets
VARIABLES
  \* @type: Set(Int);
  a,
  \* @type: Set(Int);
  b,
  \* @type: Set(Int);
  fault
Init == a \in SUBSET (1..4) /\ b \in SUBSET (1..4) /\ fault \in SUBSET (1..4)
Next == UNCHANGED <<a,b,fault>>
HonestMeet(p,q) == (Cardinality(a) >= p /\ Cardinality(b) >= q /\ Cardinality(fault) <= 1) => (a \cap b) \ fault # {}
Safe == HonestMeet(3,3)
Bug == HonestMeet(3,2)
====
