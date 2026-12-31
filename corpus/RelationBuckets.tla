---- MODULE RelationBuckets ----
EXTENDS Integers, FiniteSets, Sequences
VARIABLE
  \* @type: Set({id: Int, bins: Seq(Set(Int))});
  buckets
Init == buckets = {[id |-> 0, bins |-> <<{1},{}>>]}
Fill == /\ 1 = Cardinality(buckets')
        /\ \A r \in buckets':
              /\ r.id \in 0..1
              /\ 2 = Len(r.bins)
              /\ \A i \in DOMAIN r.bins: r.bins[i] \subseteq {i}
Next == Fill
Safe == /\ Cardinality(buckets) = 1
        /\ \A r \in buckets:
             /\ r.id \in 0..1
             /\ Len(r.bins) = 2
             /\ r.bins[1] \subseteq {1} /\ r.bins[2] \subseteq {2}
Inv == Safe /\ ENABLED Fill
Bad == \A r \in buckets: r.bins[2] = {}
Other == \A r \in buckets: r.id = 0
====
