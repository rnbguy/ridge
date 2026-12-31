---- MODULE OrderedRows ----
EXTENDS Integers, FiniteSets, Sequences
VARIABLE
  \* @type: Seq(Int -> Set(Int));
  rows
Init == rows = <<[k \in 1..1 |-> {1}], [k \in 1..2 |-> {k}]>>
Rows == \E a \in SUBSET {1}, b \in {{},{1},{2}}, c \in SUBSET {2}:
          rows' = <<[k \in 1..1 |-> a], [k \in 1..2 |-> IF k = 1 THEN b ELSE c]>>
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
