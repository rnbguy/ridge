---- MODULE RelationScope ----
EXTENDS Integers, FiniteSets, Sequences
VARIABLE
  \* @type: Seq(Set(Int));
  rows
Init == rows = <<{0},{}>>
Width == Len(rows') = 2
Conditional == Width /\ \A i \in DOMAIN rows': i = 1 => Cardinality(rows'[i]) = 0
Partial == Width /\ \A i \in {1}: Cardinality(rows'[i]) = 0
Lower == Width /\ \A i \in DOMAIN rows': Cardinality(rows'[i]) >= 0
Alternative == Width /\ \A i \in DOMAIN rows': Cardinality(rows'[i]) = 0 \/ 3 \in rows'[i]
Next == Conditional
Inv == rows[2] = {}
====
