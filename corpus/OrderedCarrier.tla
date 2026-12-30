---- MODULE OrderedCarrier ----
EXTENDS Integers, FiniteSets
VARIABLES
  \* @type: Set(Int);
  s,
  \* @type: Set(Int);
  t,
  \* @type: Int -> Int;
  f
Init == s = {1} /\ t = {1} /\ f = [i \in {1} |-> i+1]
Next == \E a \in SUBSET {1,2,3}:
        \E k \in a:
          /\ s' = a
          /\ t' = {k}
          /\ f' = [i \in {k} |-> i+1]
Inv == /\ Cardinality(t) = 1 /\ t \subseteq s /\ DOMAIN f = t
       /\ \A i \in DOMAIN f: f[i] <= 4
Bad == 3 \notin DOMAIN f
====
