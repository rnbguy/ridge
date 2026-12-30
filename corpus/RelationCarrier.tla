---- MODULE RelationCarrier ----
EXTENDS Integers, FiniteSets
VARIABLES
  \* @type: Set(Int);
  s,
  \* @type: Set(Int);
  t,
  \* @type: Int -> Int;
  f
Init == s = {1} /\ t = {1} /\ f = [i \in {1} |-> i+1]
Next == /\ DOMAIN f' = t'
        /\ t' \subseteq s'
        /\ s' \subseteq {1,2,3}
        /\ Cardinality(t') = 1
        /\ \A i \in DOMAIN f': f'[i] = i+1
Inv == /\ Cardinality(t) = 1 /\ t \subseteq s /\ DOMAIN f = t
       /\ \A i \in DOMAIN f: f[i] <= 4
Bad == 3 \notin DOMAIN f
====
