---- MODULE RelationRows ----
EXTENDS Integers, FiniteSets, Sequences
VARIABLE
  \* @type: Seq(Int -> Set(Int));
  rows
Init == rows = <<[k \in 1..1 |-> {1}], [k \in 1..2 |-> {k}]>>
Rows == /\ \A i \in DOMAIN rows':
             /\ 1..i = DOMAIN rows'[i]
             /\ \A k \in DOMAIN rows'[i]:
                   /\ 2 > Cardinality(rows'[i][k])
                   /\ \A a \in rows'[i][k]: k <= a /\ a <= i
        /\ 2 = Len(rows')
Next == Rows
Safe == /\ Len(rows) = 2
        /\ \A i \in DOMAIN rows:
              /\ DOMAIN rows[i] = 1..i
              /\ \A k \in DOMAIN rows[i]:
                     /\ rows[i][k] \subseteq k..i
                     /\ Cardinality(rows[i][k]) <= 1
Inv == Safe /\ ENABLED Rows
Bad == 2 \notin rows[2][1]
Other == rows[1][1] # {}
====
